function outim=Deform_it(im,wo,ho);
%This function rescales an image in woxho blocks by averaging, not by
%interpolation. 

[h,w,d]=size(im); 
outim=zeros(ho,wo,d);

grid_h=h/ho;
grid_w=w/wo;



    %stepsize needed to get 'initval.hgt' gridlines in old image (can be larger or smaller than 1)
[XI,YI] = meshgrid(1:grid_w:w,1:grid_h:h);

for i=1:d
	buf=double(im(:,:,i))+1;  %R/G or B image
	outbuf=interp2(buf,XI,YI);
	outim(:,:,i)=outbuf;
end
%outim = uint8(round(outim - 1));