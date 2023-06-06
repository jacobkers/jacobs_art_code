function outim=Deform_it(im,wo,ho);
% 'Use this section for a Quicksheet'
%------------------------------------------------------------------
    %This function rescales an image in woxho blocks by averaging, not by
    %interpolation.  Jacob Kers 2007 or so
% 'End of Quicksheet section'


if nargin <3
    close all;
    pth='D:\jkerssemakers\My Documents\JK Art Recent\2016_99 Art_Beelden\';
    nme='2017_04_28 09 Scilly Ladies Vet Race Approaching.jpg';
    wo=200;
    ho=500;
    loadim=imread(strcat(pth,nme))+1;
    im=double(loadim);
end


[hh,ww,dd]=size(im); 
outim=zeros(ho,wo,dd);

gridax_w=linspace(1,ww,wo);
gridax_h=linspace(1,hh,ho);

[XI,YI] = meshgrid(gridax_w,gridax_h);

for ii=1:dd
	buf=double(im(:,:,ii))+1;  %R/G or B image
	outbuf=interp2(buf,XI,YI);
	outim(:,:,ii)=outbuf;
end
outim = uint8(round(outim - 1)); 
if nargin <3
    figure(1); subplot(1,2,1); imshow(loadim); shading flat;
    figure(1); subplot(1,2,2); imshow(outim); shading flat
end

%outim = uint8(round(outim - 1));