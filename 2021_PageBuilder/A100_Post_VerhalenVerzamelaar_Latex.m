function A100_Post_VerhalenVerzamelaar_Latex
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
bookdir=[photoprintdir, 'DB040_', bookname '\Catalogue_DB040_Book_All_madeJuly_14_2021_16_51\'];
bookmatdir=[bookdir '\cat_mats\'];

formatOut = 'mmmm dd yyyy HH_MM_SS_AM';
diary([bookdir,'A100_',bookname , '_final_',datestr(now,formatOut),'.txt']);



load([bookmatdir,'PlacedPerPage.mat'],'PlacedPerPage');
load([story_indir 'DB040_Book_All.mat'], 'Chapters','NameList', 'DirList', 'TypeList','OtherLists');

%% get related artwork
[catnumbers,catstrings]=xlsread(strcat(DB_pth,DB_xls));
[~, ~,DB_props]=fetch_entries(catnumbers,catstrings);
DB_props = rmfield(DB_props,{'TypesAvailable','Statustypes'});



%%starting formats Latex
disp('\documentclass{book}');
disp('\usepackage[utf8]{inputenc}');
disp('\title{Verhalen}');
disp('\author{Jacob Kerssemakers }');
disp('\date{}');
disp('\renewcommand*\contentsname{Inhoud}');
disp('\usepackage{natbib}');
disp('\usepackage{graphicx}');
disp('\begin{document}');
disp('\maketitle');
disp('\tableofcontents');
%disp('\newpage');


%% 2) walk the themes
[~,L_Chapt]=size(Chapters);
for ch_i=1:L_Chapt
    thischapter=['\chapter{', char(Chapters(ch_i).Name), '}'];
     disp(thischapter);  disp(' ');   
    L_sections=length(Chapters(ch_i).Sections);
    for sc_i=1:L_sections        
        filecontent=textread(Chapters(ch_i).Sections(sc_i).story_path, '%s', 'delimiter', '\n','whitespace', '');    
        this_section=['\section{', char(Chapters(ch_i).Sections(sc_i).story_name), '}'];
        disp(this_section);  disp(' ');              
        disp(char(filecontent));            
        disp('\\');
        disp('\\'); 
         if isfield(Chapters(ch_i).Sections(sc_i),'artworks_names')
            [timeslot,artwork_lines]=make_extended_art_lines(Chapters(ch_i).Sections(sc_i),PlacedPerPage,DB_props);           
            disp(timeslot);                     
            disp('\\');
            disp('\\');
            disp('\textbf{werken}');
            disp(artwork_lines);                
            disp('\\');
            disp('\\');
         end

        if 0&isfield(Chapters(ch_i).Sections(sc_i),'extras_names')
            extras_lines=make_list2lines(Chapters(ch_i).Sections(sc_i).extras_names);
        disp(['extras: ' extras_lines]);     
        disp(' '); 
        end
        if isfield(Chapters(ch_i).Sections(sc_i), 'easel_name')
            easel_lines=make_list2lines(Chapters(ch_i).Sections(sc_i).easel_name);
            disp('\textbf{gemaakt met: }');
            disp(easel_lines);  

        end
        if 0 & isfield(Chapters(ch_i).Sections(sc_i), 'location_name')
            disp('lokatiefotos:');    
            disp(char(Chapters(ch_i).Sections(sc_i).location_name));
            disp('');
        end

    end
end
disp('\end{document}');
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
    easel_DB_props_thisart.code{ii,1}=thiscode;
    idx=find(strcmp(codelist,thiscode));
    easel_DB_props_thisart.name{ii,1}=allentries(idx,(strcmp(Headers,'naam')));
    easel_DB_props_thisart.path{ii,1}=allentries(idx,(strcmp(Headers,'dir')));
end


function story_entries=get_story_info(story_code,all_story_entries);
    Headers=all_story_entries(1,:);
    allentries=all_story_entries(2:end,:);
    c1=find(strcmp(Headers,'code'));
    codelist=allentries(1:end,find(strcmp(Headers,'code')));
    story_DB_props_thisart.code=story_code;
    idx=find(strcmp(codelist,story_code));
    story_DB_props_thisart.code=allentries(idx,(strcmp(Headers,'code')));
    story_DB_props_thisart.file=allentries(idx,(strcmp(Headers,'filenaam')));
    story_DB_props_thisart.project=allentries(idx,(strcmp(Headers,'project')));
    story_DB_props_thisart.prepath=allentries(idx,(strcmp(Headers,'prepath')));
    story_DB_props_thisart.titel=allentries(idx,(strcmp(Headers,'titel')));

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
        case 'line', name_lines=[name_lines ,artname, '; '];
    end
end
end
name_lines=Replace_underscores(name_lines);



function [timeslot,artwork_lines]=make_extended_art_lines(thistheme,PlacedPerPage,DB_props);
namelist=thistheme.artworks_names;

artwork_lines=[];
timeslot=[];

LN=length(namelist);
if LN>0
firstwork=char(namelist{LN}); 
firstdate=firstwork(1:10);
lastwork=char(namelist{1});
lastdate=lastwork(1:10);
timeslot=Replace_underscores(['\textbf{periode:} van ', firstdate, ' tot ', lastdate]);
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
    artname_short=clean_artname(artname_short, thistheme);
    artname_date=Replace_underscores(artname(1:7));
    %get figure number
    idx1=find(strcmp(namelist{ii}, PlacedPerPage.NameList));
    artname_figno=char(PlacedPerPage.PageIndices(idx1));
    %get DB properties
    idx2=find(strcmp(namelist{ii}, DB_props.FileNames));
      
    DB_props_thisart=structAdapt(DB_props,idx2);
    width=num2str(DB_props_thisart.Length);
    height=num2str(DB_props_thisart.Height);
    tech=char(DB_props_thisart.Technique);
  
    
    switch typo
        case 'block',artwork_lines{ii}=artname_short;
        case 'line' 
            catline=Replace_underscores(['Fig.', artname_figno,blanks(1) ,'"',artname_short,'"',blanks(1), ...
             tech,blanks(1), width, 'x',height,'cm', blanks(1),...
             '(',artname_date,');',blanks(1),]);
            artwork_lines=[artwork_lines ,catline];
    end
end
end

function story_artidx=get_artwork(entries,ctx);
LE=length(DB_props_thisart.Context);
matches=zeros(LE,1);
for ii=1:LE
    ctxi=char(DB_props_thisart.Context{ii});
    rnki=DB_props_thisart.Ranking(ii);
    matches(ii)=(contains(ctxi,ctx)&&rnki>2);
end
story_artidx=find(matches==1);

function artname=clean_artname(artname, thistheme);
%remove specific words from name
switch thistheme.story_code
    case 'Blos20'  
        rmWords=[{''}];
        rpWords=[{''}];  
    case'Zut20'   
        rmWords=[{'Zutphen'}];
        rpWords=[{''}];  
    case 'Klo21'    
        rmWords=[{'Kloostertuin'}]; 
        rpWords=[{''}];  
    case 'IrCL19'  
        rmWords=[{'Kilrelig'}];
        rpWords=[{''}];  
    case 'KATW'    
        rmWords=[{'Katwijk'}];   
        rpWords=[{''}];  
    case 'NWS'     
        rmWords=[{'Noordwijk'},{'Schilderfestival_'}];
        rpWords=[{''},{''}];  
    case 'Vor16'   
        rmWords=[{''}];
        rpWords=[{''}];  
    case 'Laz11' 
        rmWords=[{'Lanzarote'}];
        rpWords=[{''}];  
    case 'Fra11'
        rmWords=[{'France'}];
        rpWords=[{''}];  
    case 'IJs11'
        rmWords=[{'Iceland'}];
        rpWords=[{''}];  
    case 'TIJG'   
        rmWords=[{''}];
        rpWords=[{''}];  
    case 'Aru85'
        rmWords=[{''}];
        rpWords=[{''}];  
    case 'SCIL'
        rmWords=[{'Scilly'}];
        rpWords=[{''}]; 
    case 'VELO'
        rmWords=[{''}];
        rpWords=[{''}];  
end
Lw=length(rmWords);
for ii=1:Lw
    rm_pattern=char(rmWords{ii}); 
    L_rm=length(rm_pattern);
    rp_pattern= char(rpWords{ii}); 
    L_rp=length(rm_pattern);
    k = strfind(artname,rm_pattern);
    if ~isempty(k)
        if k>1
            artname=[artname(1:k-1) rp_pattern artname(k+L_rm+1:end)];
        else
            artname=[rp_pattern artname(k+L_rm+1:end)];
        end
    dum=1;   
    end
    
end
