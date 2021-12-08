function A001_WritingsOnTheWall
    %perform linewise detection via cols
    % perform linewise detection via rows
    % combine
    % filament these points
    % write the resulting picture
skips=1;
maxsize=1000;
sig=3;
detectspots=1;
addnoise=0.5;

initval.GaussLongAxis=maxsize/250;
%initval.GaussLongAxis=maxsize/100;
initval.GaussShortAxis=initval.GaussLongAxis/2;
initval.GaussSearchRadius=2*initval.GaussLongAxis;
initval.GaussSkipRadius=initval.GaussLongAxis/2;
initval.weighpointsbyintensity=1; 

initval.impth='D:\jkerssemakers\My Documents\JK Art Recent\2016_09 Notes\Images\GronnThesis\GronnLabBook01\';
initval.impth='D:\jkerssemakers\My Documents\JK Art Recent\2016_09 Notes\Images\H-Index\';
initval.filamentimagepth=strcat(initval.impth,'Filaments\');
%initval.imname='IMAG6261.jpg';

datacontainer='D:\jkerssemakers\My Documents\JK Art Recent\2016_09 Notes\NotesResult.mat';
tic
files = dir(strcat(initval.impth,'*.jpg')); 	
[ff,~]=size(files);   
for fil=1:ff
if detectspots  
    %1Read an wall Photo; make it grey scale; 
    initval.imname=files(fil).name;

    im=double(imread(strcat(initval.impth,initval.imname))); 
    if maxsize>0, 
        im=double(Scale_it(im,maxsize,maxsize));
    end
  
    [rr,cc,dd]=size(im);
 
    imR=im(:,:,1);
    if dd>1
        imG=im(:,:,2);
        imB=im(:,:,3);
    else
        imG=imR;
        imB=imR;    
    end
    GreyIm=-ceil(imB+imG+imR)/3;   
    %GreyIm=-ceil(imB)/1;   %this somehow minimizes blue lines...    
    if addnoise>0;
        NoiseIm=addnoise*rand(rr,cc)*range(GreyIm(:));
        GreyIm=GreyIm+NoiseIm;
    end
       
    %flatten it
    initval.Tiles=14;
    [BackIm,~]=A005_GetBackgroundSquares(GreyIm,initval);
    FlatIm=GreyIm-BackIm;

    points1=A010_Peakdetection_linewise(FlatIm,sig);
    points2=A010_Peakdetection_linewise(FlatIm',sig); 
    %save(datacontainer,'points1','points2','FlatIm');
else
    load(datacontainer);
    [rr,cc]=size(FlatIm);
end
%%
filapoints=[points1;[points2(:,2) points2(:,1) points2(:,3)]];
%filapoints=[points1];
%filapoints=[points2(:,2) points2(:,1) points2(:,3)];

filapoints=[filapoints(:,2) filapoints(:,1), filapoints(:,3)];
ff=length(filapoints);
[~,idx]=sort(rand(ff,1));
filapoints=filapoints(idx,:);
filapoints=filapoints(1:skips:end,:);
close all
pcolor(flipud(FlatIm)); shading flat; colormap bone; axis square; hold on
plot(filapoints(:,1),rr-filapoints(:,2)+1,'ro', 'MarkerSize',2); hold on;
title('The Writing is On The Wall!')
axis equal
pause(2);


%%
close (gcf);
pause(0.1);
A020_Filament_it(filapoints,FlatIm,initval);

end