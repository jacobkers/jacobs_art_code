function A020_Build_picture_from_pre_madelist
tic; close all;
ArtDesign=A001_SetGlobalDesign;
inpath=ArtDesign.outpath;       
InFileName='2017_02_18 Horizons_T201603_sample01_designrun';
OutFileName=strcat(InFileName(1:end-9),'photoprint');
load(strcat(inpath,InFileName));


Build_picture_from_blocks(...
    ArtDesign,OutFileName,hh,ww,...
    placelist,imstoplace,'realpics',...
    180 ,'MaxContrast','photoprint'); 
toc
%'realpics' 'tiles'
%'AsIs'  'MaxContrast'
