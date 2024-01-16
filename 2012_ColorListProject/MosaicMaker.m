function MosaicMaker;
    %This program codes an image in other images, such that a mosaic of varying
    %size is made. JacobKers2012
   close all
    switch 4
       case 4
            initval.inpath='D:\jkerssemakers\My Documents\Art_and_Leisure\Art\MatlabImageMap\ColorListProject\';
            initval.FileName='Reichstag.jpg'; %tether  

      figure;              
    end
    initval.cmperpixel=0.09;
    initval.crudeness=200;  %The higher, the quicker the splitting will stop
   
    initval.minsize=80; %smaller areas will not be splitted
    initval.maxarea=10000; %larger areas will be splitted
    initval.maxaspectratio=10; %longer areas will be splitted
    initval.blackline=0;
    initval.matchit=1;
    
%     initval.k1=1;   %relative weight of aspect ratio to brightness
%     initval.k2=5;   %relative weight of color to brightness
    initval.modus='auto';
    initval.precooked=1; %if directory is already analyzed (user input)
     initval.outpath=initval.inpath;
    
    dum=Get_Areas(initval);

end

function dum=Get_Areas(initval)
	%-------------------------------------------------
	%This program will split an image in succesive rectangles
	%A rectangles is split horizontally or vertically, via a stepfit on its column
	%or row values respectively. This is essentially analogous to a one-D
	%stepfit on a position-time track
	
	% The user input is the 'crudeness' of rectangles to be made.
	% later, the set of squares can be fitted with other images, via aspect ratio,
	% average value etc.
	
	%output: [pos_w0 pos_h0 w h  Av_red Av_gre Av_blu]'
	%------------------------------------------------------------
	
	%Main Sequence-------------------------------------------------
	%function Get ori_image
    source=strcat(initval.inpath,initval.FileName);        
	im=imread(source); 
	subplot(2,2,1), imagesc(im);, title('Original image');
    axis equal tight
	im=double(im)+1;
	[h,w,d]=size(im);
	treshold_found=[]; 
	mapnumbers=[];
	dont_stop=1;
	cnt=0;
	
	%Main--------------------
	%Make an estimate of the treshold by autovariance of image--     
    
    [done_list,N]=Iterative_split(im,initval);      
    areas=Convert_Result(done_list,im,initval); 
    
    outim=Build_image_from_areas(im,areas);
    
    temp_im=uint8(round(outim-1)); 
	subplot(2,2,3), ; imagesc(temp_im); dum=1; titl=strcat(int2str(N) , ' Pictures Mapped using MyColorList');
    axis equal tight; 	Title(titl);

   % dum=Build_Plein_AirList;
    dlmwrite('Areas.txt',areas','\t');       csvwrite('Areas.csv',areas');
	dum=1;
	%-----------------------------------------------------
end

 function imout=Build_image_from_areas(im,areas);
    %input[pos_w0 pos_h0 w h  R G B]
      [r,c,d]=size(im);
      imout=zeros(r,c,d); 
      la=length(areas);
      for i=1:la
          w0=areas(i,1);
          h0=areas(i,2);
          w1=w0+areas(i,3);
          h1=h0+areas(i,4);
          
          imout(h0:h1,w0:w1,1)=areas(i,5); %Red
          imout(h0:h1,w0:w1,2)=areas(i,6); %Green
          imout(h0:h1,w0:w1,3)=areas(i,7); %Blue
      end
    dum=1;
 end     
     
     
 function areas=Convert_Result(done_list,im,initval);
%input:im,  done_list[, crudeness w0, h0, w, h, dcval]
%output: [pos_w0 pos_h0 w h  Av_red Av_gre Av_blu]'
 ld=length(done_list(1,:));
 areas=[];
 stringlist=[];
 for i=1:ld
      h0=done_list(5,i)-1;
      w0=done_list(4,i)-1;
      w1=done_list(2,i);
      w2=done_list(2,i)+w0;
      h1=done_list(3,i);
      h2=done_list(3,i)+h0;
      sub_im=im(h1:h2,w1:w2,:); 
      R=ceil(mean(mean(sub_im(:,:,1))));
      G=ceil(mean(mean(sub_im(:,:,2))));
      B=ceil(mean(mean(sub_im(:,:,3))));
      
      rgb=[R G B];    
      if initval.matchit==1, 
          [description,rgb]=NamesColor(rgb); 
          x0=initval.cmperpixel*w1; %startpos x
          y0=initval.cmperpixel*h1; %startpos y
          br=initval.cmperpixel*w0; %breedte
          hg=initval.cmperpixel*h0; %hoogte
         str='                                                                             ';
         str1=['Nr',num2str(i),' Hor',num2str(x0), 'cm', ' Ver',num2str(y0), 'cm', ' W',num2str(br), 'cm', ' H',num2str(hg), 'cm ' ,  description{1}(:)'];
         lstr=length(str1);
         str(1:lstr)=str1
        stringlist=[stringlist;str];
      end  %find a best match 
      
      areas=[areas [w1 h1 done_list(4,i) done_list(5,i) rgb]'];
      
 end
 
 areas=areas';
 
 %%%%%%%%%%%%%%%%5Output
 %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%5
 initval
 maximumwidt=max(initval.cmperpixel*areas(:,3))
 maximumheight=max(initval.cmperpixel*areas(:,4))
 [r,c,~]=size(im);
 workwidth=initval.cmperpixel*c
 workheight=initval.cmperpixel*r
 workarea_sqmeter=workwidth*workheight/10000
 stringlist
 %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
 
 end

function [done_list,N]=Iterative_split(im,initval);
	%work through the to_split_list until it is empty.
        %pick an unflagged sub_im from to_split_list
        %split the sub_im (Split_it); store the crudeness_ratio
        %check if the treshold is passed. If so:
            %remove the old sub_im from the to_do_list
            %add the new sub_ims to the 'done-list
	%output: a collection of squares that covers the whole image(!);  a number of images found for this treshold 
	
	[h,w,d]=size(im);
	temp_im=0*im;
	to_do_list=[initval.crudeness+1 1,1,w,h]';       %[w0, h0, w, h, dcval, crudeness]
	done_list=[];
	to_do_list_nw=[];
	changes=1;
	while changes==1
        li=length(to_do_list(1,:));
        for i=1:li
            h0=to_do_list(5,i)-1;         w0=to_do_list(4,i)-1;         w1=to_do_list(2,i);
            w2=to_do_list(2,i)+w0;        h1=to_do_list(3,i);           h2=to_do_list(3,i)+h0;
            sub_im=im(h1:h2,w1:w2,:);
            if initval.blackline==1, fr=1; else fr=0; end;   
            outbuf=Split_it(sub_im,initval);            %output gives relative coordinates
            outbuf(2,:)=outbuf(2,:)+w1-1;               %adjust to absolute coordinates : [crudeness w0 h0 w h greyval]
            outbuf(3,:)=outbuf(3,:)+h1-1;  
     
             if (outbuf(1,1) < initval.crudeness) & (h0*w0<initval.maxarea)   %one might stop  
                    done_list=[done_list (to_do_list(:,i))];  %take the last one as 'done'
                    for j=1:d 
                           temp_im(h1+1+fr:h2-fr,w1+fr:w2-fr,j)=mean(mean(sub_im(:,:,j))); %show it
                    end
             else                                    %correct split, addit
                    to_do_list_nw=[to_do_list_nw outbuf];   %take the new ones as 'to do'
            end     
        end
        to_do_list=to_do_list_nw;
        to_do_list_nw=[];
        if length(to_do_list)==0, changes=0;,end         %all sub_ims have passsed the treshold
	end
	N=length(done_list);
	temp_im=uint8(round(temp_im-1)); 
	subplot(2,2,2), ; imagesc(temp_im); dum=1; titl=strcat(int2str(N) , ' Pictures Mapped');
    axis equal tight; 	Title(titl);
    dum=1;
end
    
function [FileName,PathName,im]=Get_file(initval) 
%This function allows to select an image file
    cd(initval.inpath);
	[FileName,PathName] = uigetfile('*.jpg','Select the directory and file');
	cd(PathName);
    im=imread(FileName);
end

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
end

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
end

