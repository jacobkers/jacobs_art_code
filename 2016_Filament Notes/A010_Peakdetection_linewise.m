
function points=A010_Peakdetection_linewise(afmpic,sig)
%This function performs linewise peak detection on image. It is
%assumed background is corrected

if nargin<2
    impth='D:\jkerssemakers\My Documents\JK Art Recent\2016_09 Notes\Images\';
    files = dir(strcat(impth,'*.jpg')); 	
    [ff,kk]=size(files);              
    imname=files(3).name %300
    im=double(imread(strcat(impth,imname))); 
     [rr,cc,dd]=size(im);
    imR=im(:,:,1);
    if dd>1
    imG=im(:,:,2);
    imB=im(:,:,3);
    else
        imG=imR;
        imB=imR;    
    end

    afmpic=-ceil(imB+imG+imR)/3; 
    sig=2;
end

                               


%Make the image a long line and do peak detection
afmpic_tr=afmpic;
afm1D=afmpic(:);
[firstpeaks,betterpeaks, betterpeaksvals]=JKD1_PRF_get1Dpeaksflatbottom(afm1D,sig,0,0); 
[r,c]=size(afmpic_tr);
rws=floor(betterpeaks/r)+1; %col positions ori image
cls=betterpeaks-(rws-1)*r; %row positions
points=[cls,rws, betterpeaksvals];


if nargin<2
close all
pcolor(afmpic'); shading flat; colormap bone; axis square; hold on
plot(cls,rws,'ro', 'MarkerSize',2); hold on;
end

