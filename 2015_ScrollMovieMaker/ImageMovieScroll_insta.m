function ImageMovieScroll_insta
%This splits a panoramic picture in in equal panels slightly shifted; the images
%can be used to make a movie
%JacobKers, 6-1-07
close all;
artpath='D:\jacob\Dropbox\JK Art_recent\';
artpath='C:\Users\jkerssemakers\Dropbox\JK Art_recent\';

%files----------------------
initval.format='*.jpg';
%initval.format='*.tif';
projectpath=[artpath,'2019_01 Instagram ScrollMovies\'];
initval.inpath=[artpath,'2019_ArtDataBaseWebsite\DataBase_New2Upload\'];
initval.inpath=[artpath,'2019_ArtDataBaseWebsite\DataBase_Works\'];
initval.canvaspath=[projectpath,'CanvasInput\'];
%initval.inpath='D:\jacob\My Documents\Art\2012_12 Ander werk\';
initval.outpath=[projectpath,'\MovieOutput\'];
% initval.FileName='2018_12_29 Haagse Bos Rond.jpg';
% %initval.FileName='2018_12_24 Roffa Panorama.jpg';
% initval.FileName='2013_01_01 The Garden of Earthly Delights.jpg';
% initval.FileName='2019_01_03 The Gambia Abca Creek.jpg';
% initval.FileName='2013_01_15 Amsterdam CS Sneeuw.jpg';
% initval.FileName='2019_02_27 Kruithuis Delft.jpg';
%initval.FileName='2019_03_01 Scheveningen Haven Zuid.jpg';
%initval.FileName='2019_03_09 Donostia.jpg';
% initval.FileName='2019_03_22 De Hef.jpg';
% initval.FileName='2019_03_22 Willemsbrug.jpg';
%initval.FileName='2019_04_05 T1400 Rotterdam Blaak III.jpg';
% initval.FileName='2019_05_02 Porth Mellon Beach Scilly.jpg';
% initval.FileName='2019_05_09 Overlooking Porthcressa Bay Scilly.jpg';
%initval.FileName='2019_05_17 Scheveninger Notities.jpg';
initval.FileName='2019_05_24 Notities Fietsrek HS.jpg';

%use this to add a bar with action pics to the bottom such that the whole
%frame is exactly square
initval.storagemodus='movie'; %'movie';  %'pictures'
%initval.storagemodus='pictures';

%movie setup---------------------
initval.markerwidth=6;
initval.markerclr='R' ;% 'R'; %'G';    'B'
initval.addmarker=1;
initval.direction='righttoleft'; %'righttoleft'; %'lefttoright' ; %righttoleft'
initval.addfullimage=1;  %add extra ribbon to final 'panel' image showing full panorama

initval.addcanvas=1;
if initval.addcanvas    
    initval.canvasfilename=[initval.FileName(1:end-4),'_canvas'];
    canv_source=sprintf('%s%s',initval.canvaspath,initval.canvasfilename,'\');
    cd(canv_source);
    canvaspiclist=dir('*_canvas.jpg');
    cd(projectpath);
    canvasim=imread([canv_source, canvaspiclist(1).name]);       
else
    canvasim=[];
end

cd(initval.inpath);
source=sprintf('%s%s',initval.inpath,initval.FileName);  
im=imread(source);
cd(projectpath);
[rri,cci,di]=size(im);

%frame size---------------------------
initval.frameshift=1/400; %1/200; %relative change per subimage
initval.outwidth=820;   %used for saving
initval.vertispacing=10; %between frame and overview

[rrc,ccc,ddc]=size(canvasim);
ARc=ccc/rrc;   %canvas aspect ratio
ARi=cci/rri; %image aspect ratio

hc=initval.outwidth/ARc;
hi=initval.outwidth/ARi;

hm=initval.outwidth-1*initval.vertispacing-hc-hi;
initval.frameaspectratio=hm/initval.outwidth;  %H/W

%adjust automatically if more than one canvasim
%--------------------------------------------------------

if di==1, im=repmat(im,1,1,3);end
initval.rgb=3;

dum=build_scrollmovie(im, canvasim, initval);

function nwim=Add_ribbon(nwim,im,initval)
[r2,c2,d]=size(nwim);
[r,c,d]=size(im);
gp=initval.vertispacing;
outim=Scale_it(im,c2,'height');
gapim=255+zeros(1*gp,c2,d);
nwim=[nwim ; gapim; outim];
nwim = uint8(round(nwim - 1));

function dum=build_scrollmovie(im,canvasim,initval);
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

set(figure(1), 'visible','off');
if strcmp(initval.storagemodus, 'movie')
    vivi = VideoWriter(strcat(initval.outpath,initval.FileName(1:end-4),'.mp4'),'MPEG-4');
    open(vivi);
end

if strcmp(initval.storagemodus,'pictures');
    Nfr=2;
end

for k=1:Nfr-1
switch initval.direction
    case 'lefttoright', i=k;
    case 'righttoleft', i=Nfr-k;
end

%set coordinates
w0=round(1+(i-1)*shft);
outim=Crop_it(im,w0,h0,w,h,initval); 
if initval.addfullimage,     outim=Add_ribbon(outim,im,initval); end
if initval.addmarker,        outim=Add_markerframe(outim,im,w0,h0,w,h,initval); end
if initval.addcanvas
    outim=Add_ribbon(outim,canvasim,initval);
    %outim=outim(1:cc,1:cc,:);
end
%outim = uint8(round(outim - 1));
%close (gcf);

outim=Scale_it(outim, initval.outwidth+1,'height'); %slight over-scaling
[rr1,cc1,dd]=size(outim);
cutsize=min([rr1 cc1 initval.outwidth]);
outim=outim(1:cutsize,1:cutsize,:);
% if 0
%     
%     if k==1
%         r0=rr1-1;
%     else
%         if rr1>r0,outim=outim(1:r0,:,:,:);end
%     end
% else  %slight over-sizing to ensure end  is square
%     outim=outim(1:initval.outwidth,1:initval.outwidth,:);
% end


imshow(outim);
pause(0.1);
disp(Nfr-k)
disp('to go') 

%storage options---------------------
switch initval.storagemodus
    case 'movie' 
        writeVideo(vivi,outim);
case 'pictures'
        %write it to file%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
        lf=length(initval.FileName); 
        nr=num2str(k,'%03.0f');
        outname2=strcat(initval.outpath, initval.FileName(1:lf-4),'Frame',nr,'.jpg');
        %disp(outname2);
        imwrite(outim, outname2, 'tif');      
end
%---------------------------------
end
if strcmp(initval.storagemodus, 'movie')
    close(vivi);
end
dum=1;
%save movie-------------------


%-------------------------------
function outim=Scale_it(im,ribb,direction);
%This function scales an image via interpolation
%it needs an X and an Y scale. The smallest is taken.
%Jacob 6-1-2007
[sx,sy,rgb]=size(im); %sx=height!

switch direction
    case 'height',
        rr=linspace(1,sy,ribb);
        cc=linspace(1,sx,ceil(ribb*sx/sy));
    case 'width',
        cc=linspace(1,sx,ribb);
        rr=linspace(1,sy,ceil(ribb*sy/sx));
end

%step=max([sx/h sy/w]');
    %stepsize needed to get 'initval.hgt' gridlines in old image (can be larger or smaller than 1)
[XI,YI] = meshgrid(rr,cc);

for i=1:rgb
	buf=double(im(:,:,i))+1;  %R/G or B image
	outbuf=interp2(buf,XI,YI);
	outim(:,:,i)=outbuf;
end
outim = uint8(round(outim - 1));    %---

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