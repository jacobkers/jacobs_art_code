function ImageMovieScroll
%This splits a panoramic picture in in equal panels slightly shifted; the images
%can be used to make a movie
%JacobKers, 6-1-07
close all;

%files----------------------
initval.format='*.jpg';
%initval.format='*.tif';
initval.inpath='D:\jkerssemakers\My Documents\Art\2013_12 Werk\';
%initval.inpath='D:\jkerssemakers\My Documents\Art\2012_12 Ander werk\';
initval.outpath='D:\jkerssemakers\My Documents\Art\ArtMatlab\ScrollMovieMaker\MovieOutput\LooseFrames\';
initval.FileName='2011 Kadijksplein2.jpg';
initval.manualload=1;
initval.storagemodus='pictures' %'movie';  %'pictures'

%movie setup---------------------
initval.markerwidth=3;
initval.markerclr='R' ;% 'R'; %'G';    'B'
initval.addmarker=1;
initval.direction='lefttoright'; %'righttoleft'; %'lefttoright' ; %righttoleft'
initval.addfullimage=1;  %add extra ribbon to final 'panel' image showing full panorama
initval.vertispacing=0.01; %between frame and overview
 
%frame size---------------------------
initval.frameaspectratio=0.3;  %H/W
initval.frameshift=1/200; %1/100; %relative change per subimage
initval.outwidth=600;   %used for saving

%--------------------------------------------------------
cd(initval.inpath);
PathName=initval.inpath;

if initval.manualload==1
[initval.FileName,PathName] = uigetfile(initval.format,'Select the  data');
end
source=sprintf('%s%s',PathName,initval.FileName); 
im=imread(source);

[~,~,rgb]=size(im);
initval.rgb=rgb;

dum=build_scrollmovie(im, initval);

function nwim=Add_ribbon(nwim,im,initval)
[r2,c2,d]=size(nwim);
[r,c,d]=size(im);
gp=ceil(r*initval.vertispacing);
outim=Scale_it(im,c2,r2);
gapim=255*zeros(3*gp,c2,d);
nwim=[nwim ; gapim; outim];
nwim = uint8(round(nwim - 1));

function dum=build_scrollmovie(im, initval);
%build panel image
[r,c,d]=size(im);
w=ceil(r/initval.frameaspectratio);
% w1=ceil((c/initval.frames)-1);
% w=ceil(w1*(1+initval.overlap));     %new width
%w=ceil(initval.framewidth*c);           %frame width
shft=(initval.frameshift*w); %frame shift (still non-integer)

h0=1;
h=r;  
Nfr=ceil((c-w+1)/shft+1)-1; % max number of frames;


for k=1:Nfr-1
switch initval.direction
    case 'lefttoright', i=k;
    case 'righttoleft', i=Nfr-k;
end

%set coordinates
w0=round(1+(i-1)*shft);
outim=Crop_it(im,w0,h0,w,h,initval); 
if initval.addfullimage,     outim=Add_ribbon(outim,im,initval); end
if initval.addmarker,        outim=Add_markerframe(outim,im,w0,h0,w,h,initval);, end
%[h,w,d]=size(outim);
%outim = uint8(round(outim - 1));
%close (gcf);
outim=Scale_it(outim, initval.outwidth,1E10);
imshow(outim);
pause(0.1);

disp(Nfr-k)
disp('to go') 

%storage options---------------------
switch initval.storagemodus
    case 'movie'
F(i) = getframe(gcf);
%image(F(i).cdata);
%colormap(F(i).colormap);
case 'pictures'
%write it to file%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
lf=length(initval.FileName); 
nr=num2str(k,'%03.0f');
outname2=strcat(initval.outpath, initval.FileName(1:lf-4),'Frame',nr,'.jpg');
disp(outname2);
imwrite(outim, outname2, 'tif');      
end
%---------------------------------
end
%save movie-------------------
if strcmp(initval.storagemodus,'movie')
close all;
%movie(F,1,3);
lf=length(initval.FileName); 
outname3=strcat(initval.outpath, initval.FileName(1:lf-4),'_mov');
movie2avi(F,outname3);
end
dum=1;

%-------------------------------  
function outim=Scale_it(im,w,h);
%This function scales an image via interpolation
%it needs an X and an Y scale. The smallest is taken.
%Jacob 6-1-2007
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

function outim=Crop_it(im,w0,h0,w,h,initval);
%This function picks a section of an image
%Jacob 2011
if initval.rgb==1
outim=im(h0:h0+h- 1,w0:w0+w-1);
else
for i=1:initval.rgb
outim(:,:,i)=im(h0:h0+h-1,w0:w0+w-1,i);
end
end

function outim=Add_markerframe(outim,orim,w0,h0,w,h,initval);
%Add markerframe 
[r1,c1,rgb1]=size(orim);
[r2,c2,rgb2]=size(outim);
lox=ceil(w0*c2/c1);
hix=ceil(lox+(w*c2/c1));
loy=ceil(r2-r1*c2/c1);
hiy=r2;

%build a red marker frame--------------------------
switch initval.markerclr
    case 'R', clr=1; aclr=[2 3];
    case 'G', clr=2; aclr=[1 3];
    case 'B', clr=3; aclr=[1 2];
end
outim(loy:hiy,lox:lox+initval.markerwidth,clr)=255; %vertical line left
outim(loy:hiy,hix:hix+initval.markerwidth,clr)=255; %vertical line right
outim(loy:loy+initval.markerwidth,lox:hix,clr)=255; %horizontal line left-right top
outim(hiy-initval.markerwidth:hiy,lox:hix,clr)=255; %horizontal line left-right bot
outim(loy:hiy,lox:lox+initval.markerwidth,aclr)=0; %vertical line left
outim(loy:hiy,hix:hix+initval.markerwidth,aclr)=0; %vertical line right
outim(loy:loy+initval.markerwidth,lox:hix,aclr)=0; %horizontal line left-right top
outim(hiy-initval.markerwidth:hiy,lox:hix,aclr)=0; %horizontal line left-right bot
%--------------------------------------------------