function initval=A001_Get_initvals(catname);


%% runtime settings
initval.shortset=10E6;
initval.buildpages=1;
switch 2
    case 1, initval.block_choice='tiles';
    case 2, initval.block_choice='realpics';     
end
switch 1
    case 1, initval.quality='designrun';   
    case 2, initval.quality='photoprint';
end

%% Set paths
cur_code_pth=pwd; cd .. ; main_code_path=pwd; addpath([main_code_path '\tools']);
cd(cur_code_pth);

%Excel DB for general Art ('A') image information. 
initval.DB_inpath='C:\Users\jkerssemakers\Dropbox\JK_Art_recent\2021_ArtDataBaseWebsite\';
initval.inpath=[initval.DB_inpath 'DataBase_Works\']; 
initval.inpath_enh=[initval.DB_inpath 'DataBase_Works_Enh\']; 
initval.outpath=['C:\Users\jkerssemakers\Dropbox\JK_Art_recent\Continuous\matlab_art_output\2015_FotoPrints\Output\' catname, '\'];
if ~isfolder(initval.outpath), mkdir(initval.outpath); end


%% defaults, specials below
initval.reps=1;  %repeats to select the nicest one (say, 5)
initval.use_numbers=1;
initval.numbersize=[60 90];
initval.lanelimit=42;  %in cm; everything larger will be allocated more lanes
initval.cat_presetlanes=11;
initval.numberfraction=7;
initval.handsize=100;      % setsize to work with per page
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

initval.catalogue=catname;
initval.catalogue_type=cat_type;

