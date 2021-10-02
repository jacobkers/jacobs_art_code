function initval =Cat000_CatalogueConfigs(catalogue);
%this function collects general and specific settings


cur_code_pth=pwd;
cd ..
main_code_path=pwd;
addpath([main_code_path '\tools']);
cd(cur_code_pth);

initval.excel_databasepath=swap_path('Dropbox\JK_Art_recent\2021_ArtDataBaseWebsite\');
initval.ImageSourcePath=swap_path('Dropbox\JK_Art_recent\2021_ArtDataBaseWebsite\DataBase_Works\');
initval.outpath=swap_path('\Dropbox\JK_Art_recent\Continuous\matlab_art_output\2020_DataBase_catalogue\');
initval=Add_defaults(initval);

switch catalogue
     case 'All',            initval.buildcatno=11; 
         initval.striplength=ceil(25*initval.stripwidth);   %2000;  64 fits nice
     case 'All_Screen1',            initval.buildcatno=11.1; 
         initval.striplength=ceil(25*initval.stripwidth);   %2000;  64 fits nice

     case 'Kunsthal',       initval.buildcatno=6;
     case 'AllSales',       initval.buildcatno=4;
     case 'Animals',        initval.buildcatno=7;
     case 'Antropomorphic',   initval.buildcatno=8;
     case 'Panoramas',      initval.buildcatno=5;
          initval.striplength=ceil(25*initval.stripwidth);   %2000;  64 fits nice
     case 'Kunsthal',       initval.buildcatno=6;
     case 'Science',        initval.buildcatno=9;  
     case 'Public',         initval.buildcatno=10;
         initval.striplength=ceil(40*initval.stripwidth);   %2000;  64 fits nice
     case 'Weesp19',            initval.buildcatno=12; 
          initval.striplength=ceil(13*initval.stripwidth);   %2000;  64 fits nice
     case 'Bieb sGravezande',            initval.buildcatno=13; 
         initval.striplength=ceil(16*initval.stripwidth);   %2000;  64 fits nice   
     case 'ThisYear',            initval.buildcatno=14; 
         initval.striplength=ceil(23*initval.stripwidth);   %2000;  64 fits nice 
     case 'Zutphen',            initval.buildcatno=15; 
         initval.striplength=ceil(15*initval.stripwidth);   %2000;  64 fits nice
         
     case 'LingePoli',            initval.buildcatno=16; 
         initval.striplength=ceil(14*initval.stripwidth);   %2000;  64 fits nice
     case 'Katwijk',            initval.buildcatno=17; 
         initval.striplength=ceil(17*initval.stripwidth);   %2000;  64 fits nice
     case 'Beatrix',            initval.buildcatno=18; 
         initval.striplength=ceil(17*initval.stripwidth);   %2000;  64 fits nice
     case 'Kenia',            initval.buildcatno=19; 
         initval.striplength=ceil(17*initval.stripwidth);   %2000;  64 fits nice
     case 'Bolwerck',            initval.buildcatno=20; 
         initval.striplength=ceil(17*initval.stripwidth);   %2000;  64 fits nice
end

function initval=Add_defaults(initval);
initval.stripwidth=165; %10;  %25 %165 max
initval.stripwidth=25; %10;  %25 %165 max
initval.number_rel_height=1/1;
initval.addsold=1;
initval.addprice=0;
initval.justify=0;
initval.oneperline=0;
initval.stripwidth=165; %10;  %25 %165 max
initval.striplength=ceil(42*initval.stripwidth);   %2000;  64 fits nice
initval.blanklabels=0;       
initval.spacecolor=255;%230;%  230; %220;
initval.ribbcolor=255;
initval.ribbcolor=0;
initval.stripsperpage=15;
initval.ribb=ceil(initval.stripwidth/10);
initval.ribb=ceil(initval.stripwidth/20); 
        