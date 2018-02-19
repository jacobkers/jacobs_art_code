
function outim=Scale_it(im,w,h);
% 'Use this section for a Quicksheet'
%------------------------------------------------------------------
    %This function scales an image via interpolation
    %it needs an X and an Y scale. The smallest is taken.
    %Jacob 6-1-2007
% 'End of Quicksheet section'

if nargin <3
    close all;
    pth='D:\jkerssemakers\My Documents\JK Art Recent\2016_99 Art_Beelden\';
    nme='2017_04_28 09 Scilly Ladies Vet Race Approaching.jpg';
    w=1000;
    h=30;
    loadim=imread(strcat(pth,nme))+1;
    im=double(loadim);
end


[sx,sy,rgb]=size(im); %sx=height!

step=max([sx/h sy/w]');
    %stepsize needed to get 'initval.hgt' gridlines in old image (can be larger or smaller than 1)
[XI,YI] = meshgrid(1:step:sy,1:step:sx);

for i=1:rgb
	buf=double(im(:,:,i))+1;  %R/G or B image
	outbuf=interp2(buf,XI,YI);
	outim(:,:,i)=outbuf;
end
outim = uint8(round(outim - 1));   

if nargin <3
    figure(1); subplot(1,2,1); imshow(loadim); shading flat;
    figure(1); subplot(1,2,2); imshow(outim); shading flat
end