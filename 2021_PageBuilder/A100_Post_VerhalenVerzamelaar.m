function A100_Post_VerhalenVerzamelaar
%this function loads:
% -a 'theme' structure that was used to place images
% -a placelist output from the 'Runshell'
% ...and combines these to make a text body with proper figure references
% 
% In 'themes we find:
% %1) 'themelist': stories by label 'Ctx'
% %2) art belonging to that story 'A'
% %3) locations per artwok ('L', direct name link)
% %4) easel  or other 'bouwsel' per artwork ('B')
% %5) extras per related project ('X')

%it outputs a raw order of images
%with name & location and type (A,L,X)


showit=1;

%% 1) links
%close all;
curpth=pwd; cd ..; cd 'tools\';, addpath(pwd); cd(curpth);
story_indir=swap_path('Dropbox\JK_Art_recent\Continuous\matlab_art_output\2021_Verhalen\');
DB_pth=swap_path('Dropbox\JK_Art_recent\2021_ArtDataBaseWebsite\');
DB_art_pth=[DB_pth 'DataBase_Works\'];
DB_art_pth_enh=[DB_pth 'DataBase_Works_Enh\'];
DB_xls='Jacob KerssemakersArtDatabase.xlsx';  %source database
Ez_xls='Jacob Kerssemakers Ezels overzicht.xlsx';
Sty_xls='Jacob Kerssemakers Verhalen overzicht.xlsx';
Loc_pth=swap_path('Dropbox\JK_Art_archive\Art_Projects 2020 and before\Ezeltje\');
 

% paths to photoprint output to use
bookname='Book_All';
photoprintdir=swap_path('Dropbox\JK_Art_recent\Continuous\matlab_art_output\2015_FotoPrints\Output\');
bookdir=[photoprintdir, 'DB040_', bookname '\Catalogue_DB040_Book_Even houden\'];
bookmatdir=[bookdir '\cat_mats\'];

formatOut = 'mmmm dd yyyy HH_MM_SS_AM';
diary([bookdir,'A100_',bookname , '_final_',datestr(now,formatOut),'.txt']);



load([bookmatdir,'PlacedPerPage.mat'],'PlacedPerPage');
load([story_indir 'DB040_Book_All.mat'], 'Themes','NameList', 'DirList', 'TypeList','OtherLists');

%% get related artwork
[catnumbers,catstrings]=xlsread(strcat(DB_pth,DB_xls));
[~, ~,entries]=fetch_entries(catnumbers,catstrings);

%% 2) walk the themes
[~,L_th]=size(Themes);

for ti=1:L_th
    filecontent=textread(Themes(ti).story_path, '%s', 'delimiter', '\n','whitespace', '');
    disp(' ');        
    disp(char(Themes(ti).story_name));  disp(' ');              
    disp(char(filecontent));            disp(' ');    
     if isfield(Themes(ti),'artworks_names')
        [timeslot,artwork_lines]=make_extended_art_lines(Themes(ti).artworks_names,PlacedPerPage);           
        disp(timeslot);                     disp(' ');
        disp(['werken: ' artwork_lines]);                disp(' '); 
     end
     
    if isfield(Themes(ti),'extras_names')
        extras_lines=make_list2lines(Themes(ti).extras_names);
    disp(['extras: ' extras_lines]);     
    disp(' '); 
    end
    if isfield(Themes(ti), 'easel_name')
        easel_lines=make_list2lines(Themes(ti).easel_name);
        disp(['gemaakt met:' easel_lines]);  
        disp(' ');
    end
    if 0 & isfield(Themes(ti), 'location_name')
        disp('lokatiefotos:');    
        disp(char(Themes(ti).location_name));
        disp('');
    end
dum=1;
end
diary off;


function easel_entries=get_easel_info(story_easels,all_easel_entries);
Headers=all_easel_entries(1,:);
allentries=all_easel_entries(2:end,:);
c1=find(strcmp(Headers,'code'));
codelist=allentries(1:end,find(strcmp(Headers,'code')));
LE=length(story_easels);
easel_entries=struct('name',{[]});
for ii=1:LE
    thiscode=(story_easels{ii});
    easel_entries.code{ii,1}=thiscode;
    idx=find(strcmp(codelist,thiscode));
    easel_entries.name{ii,1}=allentries(idx,(strcmp(Headers,'naam')));
    easel_entries.path{ii,1}=allentries(idx,(strcmp(Headers,'dir')));
end


function story_entries=get_story_info(story_code,all_story_entries);
    Headers=all_story_entries(1,:);
    allentries=all_story_entries(2:end,:);
    c1=find(strcmp(Headers,'code'));
    codelist=allentries(1:end,find(strcmp(Headers,'code')));
    story_entries.code=story_code;
    idx=find(strcmp(codelist,story_code));
    story_entries.code=allentries(idx,(strcmp(Headers,'code')));
    story_entries.file=allentries(idx,(strcmp(Headers,'filenaam')));
    story_entries.project=allentries(idx,(strcmp(Headers,'project')));
    story_entries.prepath=allentries(idx,(strcmp(Headers,'prepath')));
    story_entries.titel=allentries(idx,(strcmp(Headers,'titel')));

function name_lines=make_list2lines(namelist);
name_lines=[];

LN=length(namelist);
if LN>0
cols=2;
rws=ceil(LN/cols);

typo='line';
switch typo
    case 'block'; name_lines=cell(rws,cols);  %block
    case 'line'; name_lines=[]; %line
end
for ii=1:LN
    artname=char(namelist{ii}); 
    artname_short=artname(12:end-4);
    
    switch typo
        case 'block',name_lines{ii}=artname_short;
        case 'line', name_lines=[name_lines ,artname, ' ; '];
    end
end
end



function [timeslot,artwork_lines]=make_extended_art_lines(namelist,PlacedPerPage);
artwork_lines=[];
timeslot=[];

LN=length(namelist);
if LN>0
firstwork=char(namelist{LN}); 
firstdate=firstwork(1:10);
lastwork=char(namelist{1});
lastdate=lastwork(1:10);
timeslot=['periode: van ', firstdate, ' tot ', lastdate];
cols=2;
rws=ceil(LN/cols);

typo='line';
switch typo
    case 'block'; artwork_lines=cell(rws,cols);  %block
    case 'line'; artwork_lines=[]; %line
end
for ii=1:LN
    artname=char(namelist{ii}); 
    artname_short=artname(12:end-4);
    artname_date=artname(1:10);
    idx=find(strcmp(namelist{ii}, PlacedPerPage.NameList));
    artname_figno=char(PlacedPerPage.PageIndices(idx));
    switch typo
        case 'block',artwork_lines{ii}=artname_short;
        case 'line', 
            thisartname=['Fig.', artname_figno, ' ' , artname_short, '( ', artname_date , ') ; '];
            artwork_lines=[artwork_lines ,thisartname];
    end
end
end

function story_artidx=get_artwork(entries,ctx);
LE=length(entries.Context);
matches=zeros(LE,1);
for ii=1:LE
    ctxi=char(entries.Context{ii});
    rnki=entries.Ranking(ii);
    matches(ii)=(contains(ctxi,ctx)&&rnki>2);
end
story_artidx=find(matches==1);
