function initval=A002_Get_initvals(catname);

%% runtime settings
initval.shortset=10E6;
initval.reps=1;  %repeats to select the nicest one (say, 5)
initval.use_numbers=1;
%% main paths
%buffer collection

%DB for geenral image information
initval.DB_inpath='C:\Users\jkerssemakers\Dropbox\JK_Art_recent\2021_ArtDataBaseWebsite\';

switch catname
    case 'ManualDir',
        initval.catalogue='Manual';
        initval.inpath='C:\Users\jkerssemakers\Dropbox\JK_Art_recent\Continuous\matlab_art_output\2015_FotoPrints\LandScapeStock\';
    case 'Zutphen',
        initval.catalogue='Zutphen';
        initval.inpath=[initval.DB_inpath 'DataBase_Works\'];       
end


initval.outpath=['C:\Users\jkerssemakers\Dropbox\JK_Art_recent\Continuous\matlab_art_output\2015_FotoPrints\Output\' catname, '\'];
if ~isfolder(initval.outpath), mkdir(initval.outpath); end



%% add tools dir
cur_code_pth=pwd; 
cd ..
main_code_path=pwd;
addpath([main_code_path '\tools']);
cd(cur_code_pth);

