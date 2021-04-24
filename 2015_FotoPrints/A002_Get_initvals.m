function initval=A002_Get_initvals(catname);

%% runtime settings
initval.shortset=10E6;
switch 2
    case 1, initval.block_choice='realpics';  
    case 2, initval.block_choice='tiles';
end
initval.reps=1;  %repeats to select the nicest one (say, 5)
initval.use_numbers=1;
initval.lanelimit=42;  %everything larger will be allocated more lanes
%% main paths
%buffer collection

%DB for geenral image information
initval.DB_inpath='C:\Users\jkerssemakers\Dropbox\JK_Art_recent\2021_ArtDataBaseWebsite\';
initval.inpath=[initval.DB_inpath 'DataBase_Works\']; 

switch catname
    case 'ManualDir'  %note the dir override
        initval.inpath='C:\Users\jkerssemakers\Dropbox\JK_Art_recent\Continuous\matlab_art_output\2015_FotoPrints\LandScapeStock\';
        initval.style='catalogue';  %partial place, single page
        initval.handsize=100;       %setsize to work with per page
    case 'Zutphen'
         initval.style='catalogue'; %place all, multiple fixed-size pages
         initval.handsize=100;      %setsize to work with per page
    case 'Ierland'       
        initval.style='catalogue';  %place all, multiple fixed-size pages 
        initval.handsize=100;      %setsize to work with per page
    case 'Kenia'       
        initval.style='catalogue';  %place all, multiple fixed-size pages
        initval.handsize=100;      %setsize to work with per page
    case 'Quicknotes'       
        initval.style='catalogue';  %place all, multiple fixed-size pages
        initval.handsize=100;      %setsize to work with per page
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

