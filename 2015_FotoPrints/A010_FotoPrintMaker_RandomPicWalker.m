function A010_FotoPrintMaker_RandomPicWalker(initval)
%build a random walk starting in center
%In: a table of picture properties;
%plus (later) a cell array with names
%idx widths heights RR GG BB aspectratios
%Out: this same list, with the coordinates and sizes were to place it
%JacobKers, 2015/16.-----------------------------------
dt = datestr(now, 'mmmm_dd_yyyy_HH_MM');
timestamp=datestr(now, 'HHMMSS');
reps=initval.reps;
for vv=1:reps  %repeats to select the nicest one
    ArtDesign=A001_SetArtDesign(initval);
    close all 
    %collect the initial stock
    runsettings=[];
    workset=worksetSetup(initval); 
    pg=0;
    left_to_do=length(workset.stock.NameList);
    disp(['start']);
    disp(['stock:', num2str(length(workset.stock.NameList))]);
    disp(['hand:', num2str(length(workset.hand.NameList))]);
    disp(['to_place:', num2str(length(workset.to_place.NameList))]);
    disp(['placed:', num2str(length(workset.placed.NameList))]);
    disp(['not_placed:', num2str(length(workset.not_placed.NameList))]);
    
    while left_to_do>0
        pg=pg+1;
        %% placement sequence
        workset=worksetAdapt(workset, initval,ArtDesign,'pick hand');
        workset=worksetAdapt(workset, initval,ArtDesign,'shuffle hand');        
        workset=worksetAdapt(workset, initval,ArtDesign,'build what to place');      
        [placed, not_placed, placelist,hh,ww]=workset_Placethem(workset,ArtDesign,initval);                       
        runsettings.placed=placed;
        runsettings.not_placed=not_placed;
        workset=worksetAdapt(workset, initval,ArtDesign,'store placed/not_placed',runsettings);
 
        left_to_do=length(workset.stock.NameList)+...
                      length(workset.not_placed.NameList);
               
        disp(['----------']);
        disp(['page', num2str(pg)]);
        disp(['left to do:', num2str(left_to_do)]);
        disp(['stock:', num2str(length(workset.stock.NameList))]);
        disp(['hand:', num2str(length(workset.hand.NameList))]);
        disp(['to_place:', num2str(length(workset.to_place.NameList))]);
        disp(['placed:', num2str(length(workset.placed.NameList))]);
        disp(['not_placed:', num2str(length(workset.not_placed.NameList))]);
          
        dum=1;
        
        %% build the page!
        if initval.buildpages
        [ArtDesign.PlacedImages,~]=size(placelist);
        block_choice=initval.block_choice;
        IM_props=workset.to_place.IM_props;
        DB_props=workset.to_place.DB_props;    
        switch block_choice
            case 'tiles'
                hgt=100; enh='AsIs';
            case 'realpics'
                hgt=100; enh='MaxContrast';          
        end
        switch initval.quality
            case 'designrun', quality='designrun';
            case 'photoprint', quality='photoprint';
                    hgt=180;
        end            
        Build_picture_from_blocks(dt,pg,...
            ArtDesign,hh,ww,placelist,DB_props, IM_props,...  
            block_choice, hgt,enh,quality,initval);
        end 
    end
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
     workset.not_placed.NameList=[];
     workset.not_placed.IM_props=[];
     workset.not_placed.DB_props=[];

     
 