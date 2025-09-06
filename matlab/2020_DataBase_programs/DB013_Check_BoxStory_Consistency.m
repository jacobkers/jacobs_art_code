function DB013_Check_BoxStory_Consistency
%This function reads 
%1)  names of all works in the box story list (leading)
%2)  existence of corresponding art file
%3)  exsistence of corresponding text file
%4 check if all text files are named

%Jacob Kers 2022

%------------------------------------------------------------------------
clc;
close all;
ImagePath='C:\Users\jkerssemakers\Dropbox\JK_Art_recent\2021_ArtDataBaseWebsite\';
ImageSourcePath=[ImagePath 'DataBase_Works\'];

TextPath='C:\Users\jkerssemakers\Dropbox\JK_Art_recent\Continuous\matlab_art\2021_PageBuilder\Book_texts\';
TextSourcePath=[TextPath 'text_box_art\'];
TextSourcePath=[TextPath 'text_box_autogen\'];

%1) list of images
imagelist=Scroll_ImageDirs(ImageSourcePath,'*.jpg');
fullartfilenamelist=struct2cell(imagelist);
imagelist=fullartfilenamelist(2,:)';

%2) list of texts
tlist=Scroll_ImageDirs(TextSourcePath,'*.txt');
for ii=1:length(tlist)
    if ii==1, 
        textlist={tlist(ii).filname};
    else
        textlist=[textlist; {tlist(ii).filname}];
    end
end


%2) list of excel entries
[numdat,txtdat]=xlsread([TextPath,'Jacob Kerssemakers Verhalen overzicht.xlsx'], 'Boxjes');

HeadersIN=txtdat(1,:); 

%% column actions
col=find(strcmp(HeadersIN,'naam')); %identify type column 
excelnamelist=txtdat(2:end,col);

%% loop 1: check for entries in excellist that have no image file 
LE=length(excelnamelist);
notfoundE=[];
for ii=1:LE
    thisentry=[excelnamelist{ii} '.jpg'];
    sel=find(strcmp(thisentry,imagelist)==1);
    if isempty(sel)
        notfoundE=[notfoundE; {thisentry}];
    end   
end
disp('not found in image directory:');
disp(notfoundE);

%% loop 2: check for entries in excellist that have no story file 
notfoundE=[];
for ii=1:LE
    thisentry=[excelnamelist{ii} '.txt'];
    sel=find(strcmp(thisentry,textlist)==1);
    if isempty(sel)
        notfoundE=[notfoundE; {thisentry}];
    end   
end
disp('not found in text directory:');
disp(notfoundE);

%% loop 3: check for text files in dir that were not yet entered in excel 
LF=length(textlist);
notEnteredF=[];
for ii=1:LF
    thisentry=textlist{ii};
    sel=find(strcmp(thisentry(1:end-4),excelnamelist)==1);
    if isempty(sel)
        notEnteredF=[notEnteredF; {thisentry}];
    end   
end
disp('text not found in excellist:');
disp(notEnteredF);
disp(length(notEnteredF));


