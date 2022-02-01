function captions=merge_ctx_texts
%Read text files in dir, merge them with their titles
%jacob 2022



clc;
clear all
dirlabel='text_ctx_section';
curpth=pwd;
inpath=[curpth ,'\', dirlabel,'\'];
outpath=curpth;

cd(inpath);
[numdat, textdat]=xlsread('merginglist.xlsx');
Headers=textdat(1,:);
colno.hoofdstuk=find(strcmp(Headers,'hoofdstuk')); 
Hoofdstuk=textdat(2:end,colno.hoofdstuk);
colno.code=find(strcmp(Headers,'code')); 
Context=textdat(2:end,colno.code); 
colno.titel=find(strcmp(Headers,'titel')); 
Titel=textdat(2:end,colno.titel); 
colno.textnaam=find(strcmp(Headers,'filenaam')); 
FileNames=textdat(2:end,colno.textnaam); 
cd(curpth);

lf=length(FileNames);
diary([outpath,'\',dirlabel,'._merged.txt']);
for fi=1:lf
    contextfile=char(FileNames(fi));                 
    disp(contextfile);
    disp(char(Hoofdstuk(fi)));
    disp(char(Context(fi)));
    disp(char(Titel(fi)));
    disp('Begin TEXT');
    filecontent=textread([inpath, '\',contextfile], '%s', 'delimiter', '\n','whitespace', ''); 
    disp(char(filecontent));
    disp('Einde TEXT');  
    disp(' '); 
    disp(' '); 
end
diary off;
