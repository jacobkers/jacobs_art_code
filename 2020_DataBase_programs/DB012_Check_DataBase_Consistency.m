function DB012_Check_DataBase_Consistency
%This function reads 
%1) names of all works in art database 'Works' 
%2) the accompanying excel table Jacob KerssemakersArtDatabase.xlsx'
%Then, it checks for missing entries in each of these  
%Jacob Kers 2021
%------------------------------------------------------------------------
clc;
close all;
InPath='C:\Users\jkerssemakers\Dropbox\JK_Art_recent\Continuous\2038_ArtDataBaseWebsite\';
%InPath='D:\jkerssemakers\Dropbox\JK_Art_recent\2021_ArtDataBaseWebsite\';
ImageSourcePath=[InPath 'DataBase_Works\'];

%1) list of files
fullartlist=Scroll_ImageDirs(ImageSourcePath,'*.jpg');
fullartfilenamelist=struct2cell(fullartlist);
filenamelist=fullartfilenamelist(2,:)';

%2) list of excel entries
[catnumbers,catstrings]=xlsread(strcat(InPath,'Jacob KerssemakersArtDatabase.xlsx'));
[Headers, colno,entries]=fetch_entries(catnumbers,catstrings);
excelnamelist=entries.FileNames;

%% loop 1: check for entries in excel that have no file 
LE=length(excelnamelist);
notfoundE=[];
for ii=1:LE
    thisentry=excelnamelist{ii};
    sel=find(strcmp(thisentry,filenamelist)==1);
    if isempty(sel)
        notfoundE=[notfoundE; {thisentry}];
    end   
end
disp('not found in directory:');
disp(notfoundE);

%% loop 2: check for files in dir that were not entered in excel 
LF=length(filenamelist);
notEnteredF=[];
for ii=1:LF
    thisentry=filenamelist{ii};
    sel=find(strcmp(thisentry,excelnamelist)==1);
    if isempty(sel)
        notEnteredF=[notEnteredF; {thisentry}];
    end   
end
disp('not found in excellist:');
disp(notEnteredF);
disp(length(notEnteredF));
input('press any key to continue...');
clc;
if ~isempty(notEnteredF)
    List_dates_or_names_or_dirs(notEnteredF);
end


function List_dates_or_names_or_dirs(listing)
LF=length(listing);
for option=1:4
    for ii=1:LF
        fname=char(listing{ii});
        switch option
        case 1,  to_list=fname(1:end-4);
        case 2,  to_list=fname;
        case 3,  to_list=fname(1:10);
        case 4,  to_list=fname(1:4);
        end   
        disp(to_list);       
        dum=1;
    end
    disp(' ')
end



