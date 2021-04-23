function initval=A002_Get_initvals(catname);

%% runtime settings
initval.shortset=10E6;
initval.reps=1;  %repeats to select the nicest one (say, 5)
initval.use_numbers=1;
initval.lanelimit=42;  %everything larger will be allocated more lanes
%% main paths
%buffer collection

%DB for geenral image information
initval.DB_inpath='C:\Users\jkerssemakers\Dropbox\JK_Art_recent\2021_ArtDataBaseWebsite\';

switch catname
    case 'ManualDir',
        initval.catalogue='Manual';
        initval.inpath='C:\Users\jkerssemakers\Dropbox\JK_Art_recent\Continuous\matlab_art_output\2015_FotoPrints\LandScapeStock\';
        initval.style='catalogue';  %partial place, single page
    case 'Zutphen',
        initval.catalogue='Zutphen';
        initval.inpath=[initval.DB_inpath 'DataBase_Works\']; 
        initval.style='catalogue';  %place all, multiple fixed-size pages
        %initval.style='artwork';  %place all, multiple fixed-size pages
       
end


initval.outpath=['C:\Users\jkerssemakers\Dropbox\JK_Art_recent\Continuous\matlab_art_output\2015_FotoPrints\Output\' catname, '\'];
if ~isfolder(initval.outpath), mkdir(initval.outpath); end


%% add tools dir
cur_code_pth=pwd; 
cd ..
main_code_path=pwd;
addpath([main_code_path '\tools']);
cd(cur_code_pth);

