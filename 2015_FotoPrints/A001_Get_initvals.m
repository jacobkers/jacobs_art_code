function initval=A001_Get_initvals(catname);


cur_code_pth=pwd;
cd ..
main_code_path=pwd;
addpath([main_code_path '\tools']);
cd(cur_code_pth);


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


%% defaults, specials below
initval.reps=1;  %repeats to select the nicest one (say, 5)
initval.use_numbers=1;
initval.numbersize=[60 90];
initval.lanelimit=42;  %in cm; everything larger will be allocated more lanes
initval.cat_presetlanes=11;
initval.handsize=100;      %setsize to work with per page
initval.numberfraction=7;
%% main paths
%buffer collection
%DB for geenral image information
initval.DB_inpath='C:\Users\jkerssemakers\Dropbox\JK_Art_recent\2021_ArtDataBaseWebsite\';
initval.inpath=[initval.DB_inpath 'DataBase_Works\']; 
initval.inpath_enh=[initval.DB_inpath 'DataBase_Works_Enh\']; 

%default
initval.style='catalogue';  %place all, multiple fixed-size pages

if strfind(catname,'All')
    cat_type='type_All';
else
    cat_type=catname;
end

%specials
switch cat_type
    case 'ManualDir'  %note the dir override
        initval.inpath='C:\Users\jkerssemakers\Dropbox\JK_Art_recent\Continuous\matlab_art_output\2015_FotoPrints\LandScapeStock\';
    case 'Quicknotes'       
        initval.handsize=200;      %setsize to work with per page
    case 'type_All'       
        initval.handsize=200;      %setsize to work with per double page
end

initval.catalogue=catname;
initval.outpath=['C:\Users\jkerssemakers\Dropbox\JK_Art_recent\Continuous\matlab_art_output\2015_FotoPrints\Output\' catname, '\'];
if ~isfolder(initval.outpath), mkdir(initval.outpath); end


%% add tools dir
cur_code_pth=pwd; 
cd ..
main_code_path=pwd;
addpath([main_code_path '\tools']);
cd(cur_code_pth);

