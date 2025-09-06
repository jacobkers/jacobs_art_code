function outim=Deform_it(im,w1,h1);
%This function rescales an image in woxho blocks by
%interpolation. 

if nargin<3
    im=ones(500,500);
    h1=200;
    w1=300;
end

[h0,w0,d0]=size(im); 
outim=zeros(h1,w1,d0);

hgrid=linspace(1,h0,h1);
wgrid=linspace(1,w0,w1);
    %stepsize needed to get 'initval.hgt' gridlines in old image (can be larger or smaller than 1)
    
[XI,YI] = meshgrid(wgrid,hgrid);

if d0>1
    for i=1:3
	buf=double(im(:,:,i))+1;  %R/G or B image
	outbuf=interp2(buf,XI,YI);
	outim(:,:,i)=outbuf;
    end
else
    buf=double(im)+1;  %R/G or B image
	outbuf=interp2(buf,XI,YI);
	outim=outbuf;
end
outim = uint8(round(outim - 1));

if nargin<3
    imshow(outim);
end