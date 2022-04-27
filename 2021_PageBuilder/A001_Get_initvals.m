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
cd(cur_code_pth);
%Excel DB for general Art ('A') image information: 
initval.DB_inpath=swap_path('Dropbox\JK_Art_recent\2021_ArtDataBaseWebsite\');
initval.inpath=[initval.DB_inpath 'DataBase_Works\']; 
initval.inpath_enh=[initval.DB_inpath 'DataBase_Works_Enh\']; 
initval.outpath_main=swap_path('Dropbox\JK_Art_recent\Continuous\matlab_art_output\2021_Verhalen\');
initval.outpath= [initval.outpath_main, 'Output\', catname, '\'];
if ~isfolder(initval.outpath), mkdir(initval.outpath); end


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
    case 'All_34'
        collect.collector='type_All'; %%DB fields based 
        collect.specify_context_per_work='columns_All';
    case 'All_4SQ'
        collect.collector='type_All'; %%DB fields based
        collect.specify_context_per_work='columns_All';
    case 'Zutphen'  
        collect.collector='type_General'; %DB fields based 
        collect.specify_context_per_work='columns_All';
end

function artdesign=set_art_design(initval)
%This function collects the 'rules for a certain design of my RandomWalks
%These rules are written as text to the trial run version
switch initval.style
    case 'catalogue'  
        artdesign.reps=1;  %repeats to select the nicest one (say, 5)
        
        %% global page layout
        artdesign.canvas='none';  %no canvas image
        artdesign.AspectRatioImage=1.66;   %A4: 1.4142, 'catalogue=1.66', foliant=2.1875; 
        artdesign.lanes_per_page=7+2; %'catalogue:7+2, foliant:6+2'
        artdesign.BackGroundColor=[255 255 255];  %white
        artdesign.startpos='BM';  %bottom middle
        artdesign.add_lines=1; 
        artdesign.heights_framestrip=0.08; %spacing above and below images
        artdesign.block_choice='realpics'; %tiles or realpics     
        artdesign.quality='photoprint'; %'photoprint' or 'designrun'
        
        %% image selection and placement order:
        artdesign.place_order='AsIs'; %'AsIs', 'PMF', 'MPF, 'M=multi;P=pano; F=filler 
        artdesign.handsize=75;    %80  good for ratio 2.4; 60 for 1.6
        %setsize to work with per page. Larger means better packing but more spread          
        artdesign.Nmulti=1E4;      %multilane, of ~40
        artdesign.Npano=1E4;       %panos, of 302
        artdesign.Nfillers=1E4;    %small ones, of 206
        artdesign.MSkips=0;        %randomly 'decimated' designs; 0=full
        artdesign.PSkips=0;        %randomly 'decimated' designs; 0=full  
        artdesign.FSkips=0;        %randomly 'decimated' designs; 0=full
        
        %% parameters per image:       
        artdesign.annotate=1;
        artdesign.add_scalebar=0;
        artdesign.numbersize=[40 120];        
        artdesign.lanelimit=42;  %in cm; everything larger will be allocated more lanes   
        artdesign.numberfraction=7;

        %% adapt for testing
        artdesign.handsize=min([initval.shortset-1 artdesign.handsize]);
     case 'card'  
        artdesign.reps=1;  %repeats to select the nicest one (say, 5)
        
        artdesign.canvas='canvas_Card_V0.1.0.tif';  %A4 simple canvas tiff image
        %% global page layout
        artdesign.AspectRatioImage=1.4142;   %A4: 1.4142, 'catalogue=1.66', foliant=2.1875; 
        artdesign.lanes_per_page=8+2; %'catalogue:7+2, foliant:6+2'
        artdesign.BackGroundColor=[255 255 255];  %white
        artdesign.startpos='BM';  %bottom middle
        artdesign.add_lines=0; 
        artdesign.heights_framestrip=0.08; %spacing above and below images
        artdesign.block_choice='realpics'; %tiles or realpics     
        artdesign.quality='photoprint'; %'photoprint' or 'designrun'
        
        %% image selection and placement order:
        artdesign.place_order='AsIs'; %'AsIs', 'PMF', 'MPF, 'M=multi;P=pano; F=filler 
        artdesign.handsize=75;    %80  good for ratio 2.4; 60 for 1.6
        %setsize to work with per page. Larger means better packing but more spread          
        artdesign.Nmulti=1E4;      %multilane, of ~40
        artdesign.Npano=1E4;       %panos, of 302
        artdesign.Nfillers=1E4;    %small ones, of 206
        artdesign.MSkips=0;        %randomly 'decimated' designs; 0=full
        artdesign.PSkips=0;        %randomly 'decimated' designs; 0=full  
        artdesign.FSkips=0;        %randomly 'decimated' designs; 0=full
        
        %% parameters per image:       
        artdesign.annotate=1;
        artdesign.add_scalebar=0;
        artdesign.numbersize=[40 120];        
        artdesign.lanelimit=42;  %in cm; everything larger will be allocated more lanes   
        artdesign.numberfraction=7;

        %% adapt for testing
        artdesign.handsize=min([initval.shortset-1 artdesign.handsize]);
end


