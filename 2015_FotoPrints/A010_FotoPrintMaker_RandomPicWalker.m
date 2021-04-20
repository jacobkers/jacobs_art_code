function A010_FotoPrintMaker_RandomPicWalker(initval)
%build a random walk starting in center
%In: a table of picture properties;
%plus (later) a cell array with names
%idx widths heights RR GG BB aspectratios
%Out: this same list, with the coordinates and sizes were to place it
%JacobKers, 2015/16.-----------------------------------
dt = datestr(now, 'yyyy_mm_dd');
timestamp=datestr(now, 'HHMMSS');

reps=initval.reps;
for vv=1:reps  %repeats to select the nicest one
    ArtDesign=A001_SetGlobalDesign(initval);
    OutFileName=strcat(dt,' Horizons_T', timestamp,'_sample',num2str(vv,'%02.0f'),'_designrun');
    close all
    [impropsin,DB_props]=LoadRealPicList(initval);  %build all available pics
    [imstoplace,ArtDesign]=SortPicList(impropsin,ArtDesign);  %sort&select
    [hh,ww]=SetImageSize(imstoplace,ArtDesign);

    %Place all imagerectangles in order of sorting. if a rectangle cannot be
    %fitted, image will be skipped
    N_to_place=length(imstoplace.lanes);
    placelist=[];   %first one in center
    for jj=1:N_to_place; 
        placed=0;
        while placed==0
            [XX,YY]=BuildRandomWalk(imstoplace,hh,ww,jj,ArtDesign.startpos) ;
            allok=Find_FreePositions(XX,YY,placelist,imstoplace,jj,hh,ww);
            firstok=min(find(allok==1)); %second that fits
            if ~isempty(firstok);
                placed=1;
                CX=XX(1:firstok);
                CY=YY(1:firstok); 
                placelist=[placelist; [CY(firstok) CX(firstok) jj]];
            else
                placed=1;
            end
        end
    end

    [ArtDesign.PlacedImages,~]=size(placelist);
  
    if 1
    Build_picture_from_blocks(...
        ArtDesign,OutFileName,hh,ww,...
        placelist,DB_props, imstoplace,...  
        'realpics', 30,'MaxContrast','designrun',initval);
    else
        Build_picture_from_blocks(...
        ArtDesign,OutFileName,hh,ww,...
        placelist,DB_props,imstoplace,...  
        'tiles', 50,'AsIs','designrun',DB_props);
    end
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

 function [improps,DB_props]=LoadRealPicList(initval);
     %inpath='D:\jkerssemakers\My Documents\JK Art Recent\2015_11_05 Insights\ScienceStockRaw\Original\';
     cur_code_pth=pwd; 
     cd(initval.outpath);
       load('ImageProps','improps','DB_props');
     cd(cur_code_pth); 
    




