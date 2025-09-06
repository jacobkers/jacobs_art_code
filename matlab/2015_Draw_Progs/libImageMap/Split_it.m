function splitprops=Split_it(im,initval)
%This function splits an image in stepfit fashion
%determine aspect ratio
%average along longest direction over RGB %note: this promotes compact
%shapes. split this segment via simple fit; store values; add rank value; 
%input: double image, greyscale
%output: coordinates of 2 new images, %[crudeness w0 h0 w h greyval]

%functional part--------------------
[h,w,d]=size(im);
gr_im=zeros(h,w);
for i=1:d,  gr_im=gr_im+im(:,:,i); ,  end ; im=gr_im/d;  %convert to grayscale

r=(w>h)*1;
switch r
    case 1, line=mean(gr_im);    %landscape
    case 0, line=mean(gr_im');   %portrait
end
[idx,dcleft,dcright,crudeness]=Split(line,initval); 

switch r
    case 1    %landscape
        sq1=[crudeness      1      1     idx   h   dcleft];
        sq2=[crudeness      idx+1  1     w-idx h   dcright]; 
        splitprops=[sq1' sq2'];
    case 0   %portrait
        sq1=[crudeness  1 1        w   idx   dcleft];  %[crudeness w0 h0 w h greyval]
        sq2=[crudeness  1 idx+1    w   h-idx dcright]; 
        splitprops=[sq1' sq2'];
end
 %----------------------------------------------

function [idx,dcleft,dcright,crudeness]=Split(line,initval);
	%this function adresses a one-dim array 'rij'and determines the best step-fit there
    %As the aim is to map pictures, only a split in the middle part is
    %allowed
	window=length(line);
    if window>initval.minsize
        lowlim=ceil(window/4);
        Chisq=(1:window-1)*0;
        for t=lowlim:window-lowlim;
            left=line(1:t);
            right=line(t+1:window);
            dcleft=mean(left);
            dcright=mean(right);
            stp=abs(dcright-dcleft);
            Chisq(t)=(sum((left-dcleft).^2)+sum((right-dcright).^2))/(window-1);
        end
        Chisq(1:lowlim-1)=Chisq(lowlim)+1;                      %padding
        Chisq(window-lowlim:window-1)=Chisq(window-1-lowlim)+1;
        [g,idx]=min(Chisq);     
        crudeness=stp*sqrt(window);        %expected rel.step accuracy relative to background noise
        
    else
        idx=0; ,dcleft=0;,dcright=0;,crudeness=0;    %blocked split
	end


