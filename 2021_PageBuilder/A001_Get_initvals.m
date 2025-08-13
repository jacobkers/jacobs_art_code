function initval=A001_Get_initvals(catname, versionname,themename);

initval.cataloguename=catname;  %used for export naming
initval.versionname=versionname;
initval.style=themename;  %graphics placing protocol

%% runtime settings
initval.usefilenamesinprint=1;
initval.shortset=1E6;
initval.buildpages=1;


%% set how images are collected
initval.collect=set_collecting_theme(initval);

%% set page layout and image appeareance
initval.artdesign=set_art_design(initval);

%% set paths
cur_code_pth=pwd; cd .. ; main_code_path=pwd; addpath([main_code_path '\tools']);
cd(cur_code_pth); addpath(genpath(pwd));
%Excel DB for general Art ('A') image information: 
initval.DB_inpath=swap_path('Dropbox\JK_Art_recent\Continuous\2038_ArtDataBaseWebsite\');
initval.inpath=[initval.DB_inpath 'DataBase_Works\']; 
initval.inpath_enh=[initval.DB_inpath 'DataBase_Works_Enh\']; 
initval.outpath_main=swap_path('Dropbox\JK_Art_recent\Continuous\matlab_art_output\2021_Verhalen\');
initval.outpath= [initval.outpath_main, 'Output\', catname, '\'];
initval.myArtspace=set_my_ArtSpace;

if ~isfolder(initval.outpath), mkdir(initval.outpath); end

function myArtspace=set_my_ArtSpace
    %collect paths to get files from
    myArtspace.DB_pth=swap_path('Dropbox\JK_Art_recent\Continuous\2038_ArtDataBaseWebsite\');
    myArtspace.DB_art_pth=[myArtspace.DB_pth 'DataBase_Works\'];  
    myArtspace.DB_extras_pth=[myArtspace.DB_pth 'DataBase_Extras\'];
    myArtspace.DB_stories_txt_pth=[pwd,  '\Book_texts\text_ctx_all\'];
    myArtspace.DB_txt_pth=[pwd,  '\Book_texts\text_box_all\'];
    myArtspace.DB_xls='Jacob KerssemakersArtDatabase.xlsx';  %source database
    myArtspace.DB_extras_xls='Jacob KerssemakersExtrasDataBase.xlsx';
    myArtspace.Story_xls='Jacob Kerssemakers Verhalen overzicht.xlsx';
    myArtspace.Loc_pth=swap_path('Dropbox\JK_Art_recent\Continuous\2038_ArtDataBaseWebsite\DataBase_Lokaties\');
    myArtspace.Deco_pth=[pwd,  '\Book_decorations\'];
    myArtspace.ImageSourcePath=swap_path('Dropbox\');
    myArtspace.Outdir=swap_path('Dropbox\JK_Art_recent\Continuous\matlab_art_output\2021_Verhalen\');

function collect=set_collecting_theme(initval)
    % set how images are collected
    switch initval.cataloguename
    %use stories for structure
    case 'Book_Klad'
        collect.collector='type_Book';
        collect.specify_context_per_work='columns_All';
    case 'Book_Card'
        collect.collector='type_Book';
        collect.specify_context_per_work='columns_All';
    case 'Book_All' 
        collect.collector='type_Book'; %story-based selection
        collect.specify_context_per_work='columns_All';
    %%DB fields based using specific image props:
    case 'All'
        collect.collector='type_All';  
        collect.specify_context_per_work='columns_All';
    case 'Expositie'  
        collect.collector='type_Book'; %DB fields based 
        collect.specify_context_per_work='columns_All';
end

function artdesign=set_art_design(initval)
%This function collects the 'rules for a certain design of my RandomWalks
%These rules are written as text to the trial run version

%% general art settings    
artdesign.quality='photoprint'; %'photoprint' or 'designrun'
artdesign.reps=1;  %repeats to select the nicest one (say, 5)
switch artdesign.quality
       case 'designrun',  artdesign.pixperlane=70;   
       case 'photoprint', artdesign.pixperlane=300;
end 

%% image selection  rules  

artdesign.Nmulti=1E4;      %multilane, of ~40
artdesign.Npano=1E4;       %panos, of 302
artdesign.Nfillers=1E4;    %small ones, of 206
artdesign.MSkips=0;        %randomly 'decimated' designs; 0=full
artdesign.PSkips=0;        %randomly 'decimated' designs; 0=full  
artdesign.FSkips=0;        %randomly 'decimated' designs; 0=full
artdesign.ranklimit=7.5;     %works below this limit will not be selected
artdesign.prominence=[5.0 6.5 8.8]; %this sets the scaling borders of works
%below: quartersize
%>=1 up to 2: halfsize
%>=2 up to 3: lanesize
%>=3 : enlarge


%% design-specific rules
switch initval.style
    case 'catalogue'   
        %% global page layout
        artdesign.canvas='none';  %no canvas image
        artdesign.AspectRatioImage=1.66; 1.4142; %1.66;   %A4/A3: 1.4142, 'catalogue=1.66', foliant=2.1875; 
        
        artdesign.lanes_per_page=7+2; % 'catalogue v5 :7+2, foliant:6+2'
        artdesign.BackGroundColor=[255 255 255];  %white
        artdesign.startpos='BM';  %bottom middle
        artdesign.add_lines=0; 
        artdesign.heights_framestrip=0.08; %spacing above and below images
        artdesign.block_choice='realpics'; %tiles or realpics     
        artdesign.quality='photoprint'; %'photoprint' or 'designrun'
        artdesign.justification='all_leftshift'; %'all_centershift' % 'sections'
        %% image selection and placement order:
        artdesign.place_order='AsIs'; %'AsIs', 'PMF', 'MPF, 'M=multi;P=pano; F=filler 
        %artdesign.handsize=75;    %80  good for ratio 2.4; 60 for 1.6        
        %with fractionate names: 200
        artdesign.handsize=350;    %80  good for ratio 2.4; 60 for 1.6
        %% parameters per image:       
        artdesign.annotate=1;
        artdesign.add_scalebar=0;
        artdesign.add_colorcoding=1;
        artdesign.numbersize=[40 120];        
        artdesign.lanelimit=42;  %in cm; everything larger will be allocated more lanes   
        artdesign.numberfraction=7;

        %% adapt for testing
        artdesign.handsize=min([initval.shortset-1 artdesign.handsize]);
        
        %% what to do with the text
        artdesign.text_include_illustrations=1; 
        artdesign.box_acceptance=3; %for accepting ranked box stories
        artdesign.content_N_columns=1;
        artdesign.text_N_columns=5;
        artdesign.use_story_frames=0; %if 0, only a thin line, nice w/columns
        artdesign.use_full_filenames_in_text=0;
        %broad layout
        artdesign.merge_art_and_text=1;        
            %if 0, text is letters_only
            %if 1, a single pdf can be made (as in V0.0.6), 
            %....needs new pages uploading
        %if single pdf:
            artdesign.text_art_end_of_book=0;
        
        
        
       
        
    case 'card'  
        artdesign.canvas='none' %'canvas_Card_V0.1.2.tif';  %A4 simple canvas tiff image
        %% global page layout
        artdesign.AspectRatioImage=1.4142;   %A4: 1.4142, 'catalogue=1.66', foliant=2.1875; 
        artdesign.lanes_per_page=8+2; %'catalogue:7+2, foliant:6+2'
        artdesign.BackGroundColor=[255 255 255];  %white
        artdesign.startpos='BM';  %bottom middle
        artdesign.add_lines=0; 
        artdesign.heights_framestrip=0.08; %spacing above and below images
        artdesign.block_choice='realpics'; %tiles or realpics
        
        %% image selection and placement order:
        artdesign.place_order='AsIs'; %'AsIs', 'PMF', 'MPF, 'M=multi;P=pano; F=filler 
        artdesign.handsize=60;    %80  good for ratio 2.4; 60 for 1.6
         
        %% parameters per image:       
        artdesign.annotate=1;
        artdesign.add_scalebar=0;
        artdesign.numbersize=[40 120];        
        artdesign.lanelimit=42;  %in cm; everything larger will be allocated more lanes   
        artdesign.numberfraction=7;

        %% adapt for testing
        artdesign.handsize=min([initval.shortset-1 artdesign.handsize]);
        
        %% what to do with the text
        artdesign.text_include_illustrations=0;
        artdesign.text_art_end_of_book=0;
end

    


