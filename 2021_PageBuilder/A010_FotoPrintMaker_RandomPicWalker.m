function cat_outname_path=A010_FotoPrintMaker_RandomPicWalker(initval)
%build a random walk starting in center
%In: a table of picture properties;
%plus (later) a cell array with names
%idx widths heights RR GG BB aspectratios
%Out: this same list, with the coordinates and sizes were to place it
%JacobKers, 2015/16.-----------------------------------
dt = datestr(now, 'mmmm_dd_yyyy_HH_MM');
reps=initval.artdesign.reps;
    

for vv=1:reps  %repeats to select the nicest one   
    ArtDesign=initval.artdesign; 
    close all 
    %collect the initial stock
    runsettings=[];
    PagesPerChapter=[];
    PlacedPerPage=struct(   'PageIndices',{[]},...
                            'PageNos_num',{[]},...
                            'FigNos_num',{[]},...
                            'TypeList',{[]},...
                            'NameList',{[]});
    %Initialize the image set that is used to place images per page: 
   
    %to do:find and set the number of chapters to do
     cur_code_pth=pwd; 
    cd(initval.outpath);
    load('ImageProps','IM_props');
    chaps=unique(IM_props.chapter_numbers);
    cd(cur_code_pth)
    Lc=length(chaps);    
    pg=0;
    fullset=worksetSetup(initval);
    N_to_place=length(fullset.stock.NameList);
    Placed=zeros(N_to_place,1);
    
    for chi=1:length(chaps)
        chap=chaps(chi); 
        workset=fullset;
        sel=find(fullset.stock.IM_props.chapter_numbers==chap);
        workset.stock=structAdapt_Nm_Im_Db(fullset.stock,sel);
        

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
                [placed, not_placed, placelist,hh_canv_lns,ww_canv_lns]=workset_Placethem(workset,ArtDesign,initval);                       
                runsettings.placed=placed;
                runsettings.not_placed=not_placed;
                workset=worksetAdapt(workset, initval,ArtDesign,'store placed/not_placed',runsettings);

                %to do: refine left-to do: all not equal to 'D'
                 left_to_do=length(find(~strcmp(workset.not_placed.IM_props.types, 'D')))+...;
                            length(find(~strcmp(workset.stock.IM_props.types, 'D')));
                %left_to_do=length(workset.stock.NameList)+...
                 %             length(workset.not_placed.NameList); 
            disp(['----------']);
            disp(['page', num2str(pg)]);
            disp(['left to do:', num2str(left_to_do)]);
            disp(['stock:', num2str(length(workset.stock.NameList))]);
            disp(['hand:', num2str(length(workset.hand.NameList))]);
            disp(['to_place:', num2str(length(workset.to_place.NameList))]);
            disp(['placed:', num2str(length(workset.placed.NameList))]);
            disp(['not_placed:', num2str(length(workset.not_placed.NameList))]);

            L_nms=length(workset.placed.NameList);
            PageIndices=[];    
            PageNo_num=[];
            FigNo_num=[];
            for ni=1:L_nms;
                PageIndices=[PageIndices ;  {[num2str(pg) '.' num2str(ni)]}];
                PageNo_num(ni,1)=pg;
                FigNo_num(ni,1)=ni;
            end
            
            PlacedPerPage.NameList=   [PlacedPerPage.NameList ;    workset.placed.NameList];
            PlacedPerPage.PageIndices=[PlacedPerPage.PageIndices ; PageIndices];
            PlacedPerPage.PageNos_num=[PlacedPerPage.PageNos_num ; PageNo_num];
            PlacedPerPage.FigNos_num= [PlacedPerPage.FigNos_num;   FigNo_num];
            PlacedPerPage.TypeList=   [PlacedPerPage.TypeList ;    workset.placed.IM_props.types];
            
            %% build the page!
            if initval.buildpages
            [ArtDesign.PlacedImages,~]=size(placelist);
            IM_field=workset.to_place.IM_field;
            IM_props=workset.to_place.IM_props;
            DB_props=workset.to_place.DB_props;    
            switch initval.artdesign.block_choice
                case 'tiles'    ,enh='AsIs';
                case 'realpics' ,enh='MaxContrast';          
            end

            cat_outname_path=B010_Build_picture_from_blocks(dt,pg,...
                ArtDesign,hh_canv_lns,ww_canv_lns,placelist,DB_props, IM_field, IM_props,enh,initval);
            end 
        PagesPerChapter=[PagesPerChapter; [chap pg]];
        end
        
    end
    
    diary off;
    
    %save the placelist for book use
    savepath=strcat(initval.outpath, 'Catalogue_',initval.cataloguename,'_made',dt,'\cat_mats\');
    if ~isfolder(savepath),mkdir(savepath); end    
    save([savepath 'PlacedPerPage.mat'],'PlacedPerPage', 'PagesPerChapter');   
end 


 function workset=worksetSetup(initval);
     %set up lists of images to build pages for a catalogue or artwork
     cur_code_pth=pwd; 
     cd(initval.outpath);
     load('ImageProps','NameList','IM_props','DB_props','IM_field');
     cd(cur_code_pth);
     %current stock
     workset.stock.NameList=NameList;
     workset.stock.IM_props=IM_props;
     workset.stock.IM_field=IM_field;
     workset.stock.DB_props=DB_props;
     %current hand (number picked from stock)
     workset.hand.NameList=[];
     workset.hand.IM_props=[];
     workset.hand.IM_field=[];
     workset.hand.DB_props=[];
     %set that is going to be placed (inludes leftovers former round)
     workset.to_place.NameList=[];
     workset.to_place.IM_props=[];
     workset.to_place.IM_field=[];
     workset.to_place.DB_props=[];
     %succesfully placed, use for page building
     workset.placed.NameList=[];
     workset.placed.IM_props=[];
     workset.placed.IM_field=[];
     workset.placed.DB_props=[];
     %not placed, use for next placing
     workset.not_placed.NameList=[];
     workset.not_placed.IM_props=[];
     workset.not_placed.IM_field=[];
     workset.not_placed.DB_props=[];

     
 