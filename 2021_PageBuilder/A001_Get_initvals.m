function initval=A001_Get_initvals(catname);

initval.versionname='Catalogus 0.0.4';
%% runtime settings
initval.usefilenamesinprint=0;
initval.shortset=20E6;
initval.buildpages=1;
switch 2
    case 1, initval.block_choice='tiles';
    case 2, initval.block_choice='realpics';     
end
switch 2
    case 1, initval.quality='designrun';   
    case 2, initval.quality='photoprint';
end

%% Set paths
cur_code_pth=pwd; cd .. ; main_code_path=pwd; addpath([main_code_path '\tools']);
cd(cur_code_pth);

%Excel DB for general Art ('A') image information. 
initval.DB_inpath=swap_path('Dropbox\JK_Art_recent\2021_ArtDataBaseWebsite\');
initval.inpath=[initval.DB_inpath 'DataBase_Works\']; 
initval.inpath_enh=[initval.DB_inpath 'DataBase_Works_Enh\']; 
initval.outpath=swap_path(['Dropbox\JK_Art_recent\Continuous\matlab_art_output\2021_Verhalen\Output\' catname, '\']);
if ~isfolder(initval.outpath), mkdir(initval.outpath); end


%% defaults, specials below
initval.reps=1;  %repeats to select the nicest one (say, 5)
initval.annotate=1;
initval.add_scalebar=0;
initval.numbersize=[40 120];
initval.heights_framestrip=0.065; %in strip units
initval.lanelimit=42;  %in cm; everything larger will be allocated more lanes
switch 1
    case 1, initval.cat_presetlanes=7+2; %'catalogue'' ;  %8+2
    case 2, initval.cat_presetlanes=6+2; %'foliant';   
end
initval.numberfraction=7;
initval.handsize=60;    %80  good for ratio 2.4; 60 for 1.6
% setsize to work with per page. Larger means better packing but more spread 
initval.style='catalogue';  %place all, multiple fixed-size pages

cat_type='type_General';
if strcmp(catname,'ManualDir'),cat_type='type_Man'; end
if strfind(catname,'All'),     cat_type='type_All'; end
if strfind(catname,'Book'),    cat_type='type_Book'; end


%% non-default overrides by general type
switch cat_type
   case 'type_All'       
        initval.handsize=200;
end
switch catname
    case 'ManualDir'  %note the dir override
        initval.inpath='C:\Users\jkerssemakers\Dropbox\JK_Art_recent\Continuous\matlab_art_output\2015_FotoPrints\LandScapeStock\';     
    case 'QuickNotes', initval.handsize=200;  
end

%adapt for testing
initval.handsize=min([initval.shortset-1 initval.handsize]);

initval.catalogue=catname;
initval.catalogue_type=cat_type;

