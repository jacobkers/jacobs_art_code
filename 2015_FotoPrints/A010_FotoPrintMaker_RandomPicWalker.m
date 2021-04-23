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
    close all
    [NameList,IM_props,DB_props]=LoadRealPicList(initval);  %build all available pics
    
    %sort&select: list of images in order of placing
    [NameList,IM_props,DB_props, ArtDesign]=...
                          SortPicList(NameList,IM_props,DB_props,ArtDesign);
    [hh,ww]=SetImageSize(IM_props,ArtDesign,initval);

    %to be done: loop following section until end-of-page;
    %Place all imagerectangles in order of sorting. if a rectangle cannot be
    %fitted, image will be skipped
    N_to_tryplacing=length(IM_props.lanes_to_cover);
    placelist=[];   %first one in center
    for jj=1:N_to_tryplacing; 
            [XX,YY]=BuildRandomWalk(IM_props,hh,ww,jj,ArtDesign.startpos) ;
            allok=Find_FreePositions(XX,YY,placelist,IM_props,jj,hh,ww);
            firstok=min(find(allok==1)); %second that fits
            if ~isempty(firstok);
                CX=XX(1:firstok);
                CY=YY(1:firstok); 
                placelist=[placelist; [CY(firstok) CX(firstok) jj]];
            end
        end
    end
    [ArtDesign.PlacedImages,~]=size(placelist);
    
    %% build the page!
    block_choice='tiles';
    %block_choice='realpics';
    switch block_choice
        case 'tiles'
            hgt=100; enh='AsIs';
        case 'realpics'
            hgt=30; enh='MaxContrast';          
    end
    Build_picture_from_blocks(...
        ArtDesign,hh,ww,placelist,DB_props, IM_props,...  
        block_choice, hgt,enh,'designrun',initval);  
    
    
function [hh,ww]=SetImageSize(imstoplace,ArtDesign, initval)
     %SetImageSize, in two ways: 
     %1) 'artwork': make one page that will
     %approximately fit most works selected to place (classic option)
     %2  'catalogue': fixed size, multiple pages will be made
   
     im_AR=ArtDesign.AspectRatioImage;
     lanes_to_cover=imstoplace.lanes_to_cover;  %serves as stripheight
     switch initval.style
        case 'artwork' 
            
            ImageFillFraction=ArtDesign.ImageFillFraction; 
            fillfract=ImageFillFraction;

            aspectratios=imstoplace.aspectratios; 
         
            normlength=sum(aspectratios.*(lanes_to_cover^2));  %surface of pictures in stripheight units
            AA=normlength/fillfract;  %surface to offer (sets margins)

            %final page size
            hh=round(AA/im_AR)^0.5;
            ww=im_AR*hh;    
        case 'catalogue' 
            hh=ArtDesign.lanes_per_page;
            ww=im_AR*hh;
    end

 function [NameList,IM_props,DB_props]=LoadRealPicList(initval);
     %inpath='D:\jkerssemakers\My Documents\JK Art Recent\2015_11_05 Insights\ScienceStockRaw\Original\';
     cur_code_pth=pwd; 
     cd(initval.outpath);
       load('ImageProps','NameList','IM_props','DB_props');
     cd(cur_code_pth); 


