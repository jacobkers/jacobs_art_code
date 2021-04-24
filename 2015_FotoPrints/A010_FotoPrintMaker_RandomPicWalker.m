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
    %collect the initial stock
    workset=worksetSetup(initval);    
    for pg=1:1
        %sort&select: shuffle the to-be-placed images in order of placing
        %1) pick a hand
        workset=worksetAdapt(workset, initval,'pick hand');
        
        NameList=workset.hand.NameList;
        IM_props=workset.hand.IM_props;
        DB_props=workset.hand.DB_props; 
        
        [NameList,IM_props,DB_props, ArtDesign]=...
                              NameShuffle(NameList,IM_props,DB_props,ArtDesign);
        [hh,ww]=SetImageSize(IM_props,ArtDesign,initval);

        %% placement sequence
        %Place all imagerectangles in order of sorting. if a rectangle cannot be
        %fitted, image will be skipped
        N_to_tryplacing=length(IM_props.lanes_to_cover);
        placelist=[];   %first one in center
        not_placed=[];
        placedNames=[];
        notplacedNames=[];
        for jj=1:N_to_tryplacing; 
                [XX,YY]=BuildRandomWalk(IM_props,hh,ww,jj,ArtDesign.startpos) ;
                allok=Find_FreePositions(XX,YY,placelist,IM_props,jj,hh,ww);
                firstok=min(find(allok==1)); %place that fits
                if ~isempty(firstok);
                    CX=XX(1:firstok);
                    CY=YY(1:firstok); 
                    placelist=[placelist; [CY(firstok) CX(firstok) jj]];
                    placedNames=[placedNames ; IM_props.names(jj)];
                else
                    not_placed=[not_placed ; jj];
                    notplacedNames=[notplacedNames ; IM_props.names(jj)];   
                end
        end              
        [ArtDesign.PlacedImages,~]=size(placelist);
        
        
        
        
        
        
        %% build the page!
        block_choice=initval.block_choice;
        switch block_choice
            case 'tiles'
                hgt=100; enh='AsIs';
            case 'realpics'
                hgt=30; enh='MaxContrast';          
        end
        Build_picture_from_blocks(...
            ArtDesign,hh,ww,placelist,DB_props, IM_props,...  
            block_choice, hgt,enh,'designrun',initval);  
    end
end  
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

 function workset=worksetSetup(initval);
     %set up lists of images to build pages for a catalogue or artwork
     cur_code_pth=pwd; 
     cd(initval.outpath);
     load('ImageProps','NameList','IM_props','DB_props');
     cd(cur_code_pth);
     %current stock
     workset.stock.NameList=NameList;
     workset.stock.IM_props=IM_props;
     workset.stock.DB_props=DB_props;
     %current hand (number picked from stock)
     workset.hand.NameList=[];
     workset.hand.IM_props=[];
     workset.hand.DB_props=[];
     %set that is going to be placed (inludes leftovers former round)
     workset.to_place.NameList=[];
     workset.to_place.IM_props=[];
     workset.to_place.DB_props=[];
     %succesfully placed, use for page building
     workset.placed.NameList=[];
     workset.placed.IM_props=[];
     workset.placed.DB_props=[];
     %not placed, use for next placing
     workset.unplaced.NameList=[];
     workset.unplaced.IM_props=[];
     workset.unplaced.DB_props=[];

     
     function workset=worksetAdapt(workset,initval,action);
     %set up lists of images to build pages for a catalogue or artwork
     switch action
        case 'pick hand'
            L_hs=initval.handsize;
            L_st=length(workset.stock.NameList);  %stock available
            L_up=length(workset.unplaced.NameList);
            L_pc=max([0 (L_hs-L_up)]);  %stock we need (can be 0)
            
            if L_pc>0
                Lmax=min([L_st, L_hs]);  %how much to get from stock
                hand_ix=(1:Lmax)';
                stock_ix=(Lmax+1:L_st)';
                workset.hand=structAdapt_Nm_Im_Db(workset.stock,hand_ix);
                workset.stock=structAdapt_Nm_Im_Db(workset.stock,stock_ix);
            end
           dum=1;
     end
     if 0   
     %current stock
     workset.stock.NameList=NameList;
     workset.stock.IM_props=IM_props;
     workset.stock.DB_props=DB_props;
     %current hand (number picked from stock)
     workset.hand.NameList=[];
     workset.hand.IM_props=[];
     workset.hand.DB_props=[];
     %set that is going to be placed (inludes leftovers former round)
     workset.to_place.NameList=[];
     workset.to_place.IM_props=[];
     workset.to_place.DB_props=[];
     %succesfully placed, use for page building
     workset.placed.NameList=[];
     workset.placed.IM_props=[];
     workset.placed.DB_props=[];
     %not placed, use for next placing
     workset.unplaced.NameList=[];
     workset.unplaced.IM_props=[];
     workset.unplaced.DB_props=[];
     end