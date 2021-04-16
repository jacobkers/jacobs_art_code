function A010_FotoPrintMaker_RandomPicWalker
%build a random walk starting in center
%In: a table of picture properties;
%plus (later) a cell array with names
%idx widths heights RR GG BB aspectratios
%Out: this same list, with the coordinates and sizes were to place it
%
%JacobKers, 2015/16.-----------------------------------
dt = datestr(now, 'yyyy_mm_dd');
timestamp=datestr(now, 'HHMMSS');

reps=5;
for vv=1:reps  %repeats to select the nicest one
    tic
    ArtDesign=A001_SetGlobalDesign;
    OutFileName=strcat(dt,' Horizons_T', timestamp,'_sample',num2str(vv,'%02.0f'),'_designrun')
    close all
    if 0
        [~,impropsin]=BuildFakePicList; %load all available pics
    else
        impropsin=LoadRealPicList;  %build all available pics
    end
    [imstoplace,ArtDesign]=SortPicList(impropsin,ArtDesign);  %sort&select
    
    if 1
    [hh,ww]=SetImageSize(imstoplace,ArtDesign);

    %Place all imagerectangles in order of sorting. if a rectangle cannot be
    %fitted, image will be skipped
    N_to_place=length(imstoplace.lanes);
    placelist=[];   %first one in center
    for jj=1:N_to_place; 
        N_to_place-jj+1; 
        [XX,YY]=BuildRandomWalk(imstoplace,hh,ww,jj) ;
        allok=Find_FreePositions(XX,YY,placelist,imstoplace,jj,hh,ww);
        firstok=min(find(allok==1)); %second that fits
        if ~isempty(firstok);
            CX=XX(1:firstok);
            CY=YY(1:firstok); 
            placelist=[placelist; [CY(firstok) CX(firstok) jj]];
        end
    end

    [ArtDesign.PlacedImages,~]=size(placelist);
  
    if 1
    Build_picture_from_blocks(...
        ArtDesign,OutFileName,hh,ww,...
        placelist,imstoplace,...  
        'realpics', 10,'MaxContrast','designrun');
    else
        Build_picture_from_blocks(...
        ArtDesign,OutFileName,hh,ww,...
        placelist,imstoplace,...  
        'tiles', 10,'AsIs','designrun');
    end
    end
    toc
end

function [hh,ww]=SetImageSize(imstoplace,ArtDesign)
     %SetImageSize
    
    AspectRatioImage=ArtDesign.AspectRatioImage;
    ImageFillFraction=ArtDesign.ImageFillFraction;

    im_AR=AspectRatioImage;  
    fillfract=ImageFillFraction;
    
    aspectratios=imstoplace.aspectratios; 
    lanes=imstoplace.lanes;  %serves as width
    normlength=sum(aspectratios.*(lanes.^2));  %surface of pictures in width units
    AA=normlength/fillfract;  %surface to offer (sets margins)
    hh=round(AA/im_AR)^0.5;
    ww=im_AR*hh;

 function improps=LoadRealPicList;
     initval=A002_Get_initvals;
     %inpath='D:\jkerssemakers\My Documents\JK Art Recent\2015_11_05 Insights\ScienceStockRaw\Original\'; 
     infile2='ImageProps.mat';
     load(strcat(initval.inpath,infile2),'improps');




