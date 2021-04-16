function panorama_split_image_in_panels_2011;
%This splits a panoramic picture in n equal panels
%Jacob, 6-1-07
close all;
ho=100; 
wo=9000;

frmat='*.jpg';
%frmat='*.tif';

%initval.inpath='D:\Jacob\_061221Home\Art\MatLabMaterial';
initval.inpath='D:\jkerssemakers\_Recent\JK Art\2019_ArtDataBaseWebsite\DataBase_New2Upload\';
initval.FileName='2018_12_24 Roffa Panorama.jpg';
initval.panels=3;
initval.manualload=0;
initval.overlap=0.2;
initval.vertispacing=0.1;
%new image this fraction larger as compd with panel-fraction;
%placeat     w0-(i-1)/initval.panels*initval.overlap*w
initval.rgb=3;  %3 for RGB, 1 for grey
initval.addfullimage=1;  %add extra ribbon to final 'panel' image showing full panorama
cd(initval.inpath);
PathName=initval.inpath;

if initval.manualload==1
        [initval.FileName,PathName] = uigetfile(frmat,'Select the  data');
end
source=sprintf('%s%s',PathName,initval.FileName);
resultlab=initval.FileName(1:length(initval.FileName)-4);   
im=imread(source);
  
[~,~,rgb]=size(im);
initval.rgb=rgb;

nwim=build_panelimaga(im, initval);
 
if initval.addfullimage==1,     nwim=Add_ribbon(nwim,im,initval);, end

%write it to file%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
lf=length(initval.FileName);
outname2=strcat(initval.inpath, initval.FileName(1:lf-4),'_allpanels.jpg');
disp(outname2);
close all; 
nwim = uint8(round(nwim - 1));
imshow(nwim);
imwrite(nwim, outname2, 'jpg');

 function nwim=Add_ribbon(nwim,im,initval)
    [r2,c2,d]=size(nwim);
    [r,c,d]=size(im);
    gp=ceil(r*initval.vertispacing);
    outim=Scale_it(im,c2,r2);
    gapim=255*zeros(3*gp,c2,d);
    nwim=[nwim ; gapim; outim];
    close all; 
    nwim = uint8(round(nwim - 1));
    imshow(nwim);

function nwim=build_panelimaga(im, initval);
    %build panel image
    [r,c,d]=size(im);
    w1=ceil((c/initval.panels)-1);
    w=ceil(w1*(1+initval.overlap));     %new width
    h=r;  
    gp=ceil(r*initval.vertispacing);     h2=r*initval.panels+gp;  %relevant for new outimage  
    nwim=255*ones(h2,w,d);

    
 for i=1:initval.panels
                %set coordinates
    shft=ceil((i-1)/(initval.panels-1)*(w-w1))
    
    w0=1+(i-1)*c/initval.panels; w0=w0-shft;
    h0=1;
    w0
    c
    w0+w
    outim=Crop_it(im,w0,h0,w,h,initval); 
    [h,w,d]=size(outim);
    loh=(i-1)*(h+gp)+1; hih=loh+h-1;
    nwim(loh:hih,:,:)=outim;  
 end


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
%outim = uint8(round(outim - 1));
imshow(outim);
pause(3);