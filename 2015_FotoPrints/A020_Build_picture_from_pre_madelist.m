function A020_Build_picture_from_pre_madelist(initval)
tic; close all;
curpath=pwd;
ArtDesign=A001_SetGlobalDesign(initval); 
cd(initval.outpath); 
InFileName=uigetfile('Catalogue*designrun.mat','open .mat');
load(InFileName);
cd(curpath);
pg=1;
Build_picture_from_blocks(dt,pg,...
    ArtDesign,hh,ww,...
    placelist,DB_props,imstoplace,'realpics',...
    180 ,'MaxContrast','photoprint',initval); 
toc
