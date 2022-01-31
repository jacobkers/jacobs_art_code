function captions=merge_box_texts
%Read text files in dir, merge them with their titles
%jacob 2022

clc;
clear all
dirlabel='text_box_art';
curpth=pwd;
inpath=[curpth ,'\', dirlabel,'\'];
outpath=curpth;

cd(inpath);
txtfiles=dir('*.txt');
cd(curpth);

lf=length(txtfiles);
diary([outpath,'\',dirlabel,'._merged.txt']);
for fi=1:lf
    box_title=txtfiles(fi).name;   
    filecontent=textread([inpath, '\',box_title], '%s', 'delimiter', '\n','whitespace', '');                   
    disp([box_title(1:end-4), '.jpg']);
    disp(char(filecontent));
end
diary off;
