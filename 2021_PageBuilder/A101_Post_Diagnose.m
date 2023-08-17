function A101_Post_Diagnose(last_saved_path,initval)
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


if nargin<2
switch 1
    case 1
        catname='Book_All';  %first book!
        versionname='Catalogus 0.0.7';
        themename='catalogue'; 
        initval=A001_Get_initvals(catname,versionname,themename);
        initval.collect.specify_context_per_work='columns_All';
        photoprintdir=swap_path('Dropbox\JK_Art_recent\Continuous\matlab_art_output\2021_Verhalen\Output\');
        bookdir=[photoprintdir, initval.cataloguename '\Catalogue_Book_All_madeJune_06_2023_18_30'];
        last_saved_path=bookdir;
    case 2
        catname='Book_Klad';  %first book!
        versionname='Catalogus XXX';
        themename='catalogue'; 
        initval=A001_Get_initvals(catname,versionname,themename);
        initval.cataloguename='Book_Klad';
        initval.collect.specify_context_per_work='columns_All';
        photoprintdir=swap_path('Dropbox\JK_Art_recent\Continuous\matlab_art_output\2021_Verhalen\Output\');
        bookdir=[photoprintdir,  initval.cataloguename '\Catalogue_Book_All_madeApril_20_2023_18_18\'];
        last_saved_path=bookdir;
end
else
     bookname=initval.cataloguename;
     bookdir=last_saved_path;    
end

% paths to photoprint output to use
catalogus_name=initval.versionname;
drukdatum='\date{September 2022}';
showit=1;
max_page=10E6;  %to cut

%last partial page; be sure it is only filled with 'art' types


%% 1) links
%close all;
curpth=pwd; cd ..; cd 'tools\'; addpath(pwd); cd(curpth);
story_indir=swap_path('Dropbox\JK_Art_recent\Continuous\matlab_art_output\2021_Verhalen\');
DB_pth=initval.myArtspace.DB_pth;
DB_xls=initval.myArtspace.DB_xls;  %source database
Illu_pth=[curpth, '\Book_texts\illustraties\'];
Illu_xls='illustraties.xlsx'; 

if 0  %not in use now
    Txt_pth=swap_path('JK_Art_recent\Continuous\matlab_art\2021_PageBuilder\Book_texts\');
    DB_art_pth=[DB_pth 'DataBase_Works\'];
    DB_art_pth_enh=[DB_pth 'DataBase_Works_Enh\'];    
    Ez_xls='Jacob Kerssemakers Ezels overzicht.xlsx';
    Sty_xls='Jacob Kerssemakers Verhalen overzicht.xlsx';
    Loc_pth=swap_path('Dropbox\JK_Art_archive\Art_Projects 2020 and before\Ezeltje\');    
end


bookmatdir=[bookdir '\cat_mats\'];
load([bookmatdir,'PlacedPerPage.mat'],'PlacedPerPage' ,'PagesPerChapter');
load([story_indir ,initval.cataloguename,'.mat'], 'Chapters','NameList', 'DirList', 'TypeList','OtherLists');

%% namesof stored pages:
cur_path=pwd;
cd(bookdir);
page_names=dir('*.jpg');
N_pages=length(page_names);
cd (cur_path);      


%% get related artwork
[catnumbers,catstrings]=xlsread(strcat(DB_pth,DB_xls));
[~, ~,DB_props]=fetch_entries_book_art(catnumbers,catstrings, initval);
DB_props = rmfield(DB_props,{'TypesAvailable','Statustypes'});  %just a hack
DB_fullstats = analyze_DB(DB_props);

%% get illustrations
[Illu_num,Illu_list]=xlsread(strcat(Illu_pth,Illu_xls));

%% first, we run a 'diagnosis' run to get statistics, then the actual text-building is done
for run_no=1:2
switch run_no
    case 1, run_diary =0;
    case 2, run_diary =1;
end   
if run_diary 
    set_up_diary(catalogus_name, drukdatum, bookdir, initval); 
end


%% 2) walk the themes
% per chapter and per section, we may list a context intro, 
%the anecdotical stories for art and extras, then references (page and fig
%no) for artwork, locations, easels
stats_story_counter=0;
stats_box_counter=0;
stats_loc_counter=0;

if run_diary
      disp('# General');
      display_statistics_text(all_story_stats_run1,all_box_stats_run1,DB_fullstats,catalogus_name);                  
end
disp(' ');
disp(' ');
disp('# Content');
disp(' ');

[~,L_Chapt]=size(Chapters);
for ch_i=1:L_Chapt
    chapterboxcount=0;
    chapterartcount=0;
    chapter_pagelist=[];;
    thischapter=[];
    if run_diary
         disp(' ');
         disp(['## chapter: ', char(Chapters(ch_i).Name)]);
    end
    L_sections=length(Chapters(ch_i).Sections);
    for sc_i=1:L_sections 
        %% 1) write the context story
        ctxstorysource=swap_path(Chapters(ch_i).Sections(sc_i).story_path);    
        this_section=['\section{', char(Chapters(ch_i).Sections(sc_i).story_name), '}'];               
        if run_diary
            ctx_name=char(Chapters(ch_i).Sections(sc_i).story_filename);                      
           
        end
            
        %% 2) build and display the box texts
        L_et=0;
        if isfield(Chapters(ch_i).Sections(sc_i), 'boxtext_names')          
             L_et=length(Chapters(ch_i).Sections(sc_i).boxtext_names);
            %build statistics
            box_stats.N_box=L_et;              
            stats_box_counter=stats_box_counter+1;           
            if ~exist('all_box_stats')
                all_box_stats=box_stats;
            else
                all_box_stats=structConcat(all_box_stats,box_stats);
            end
        end
        
        
        
        %% 4) collect and write the artwork
         N_art=0;
         if isfield(Chapters(ch_i).Sections(sc_i),'artworks_names')
            [timeslot,artwork_lines_primary,artwork_lines_secondary,story_stats]=get_extended_art_info(Chapters(ch_i).Sections(sc_i),PlacedPerPage,DB_props, max_page);                                                           
            N_art=story_stats.N_art;
            if isfield(story_stats, 'pages')
                chapter_pagelist=sort(unique([chapter_pagelist ; story_stats.pages]));
            else
                story_stats.pages=[];
            end
            %collect statistics
            if stats_story_counter == 0
                all_story_stats=story_stats;
            else
                all_story_stats=structConcat(all_story_stats,story_stats);
            end
            stats_story_counter=stats_story_counter+1;
         end
        
         chapterartcount=chapterartcount+N_art;
 
        %location pictures
        if 0  && isfield(Chapters(ch_i).Sections(sc_i), 'location_name')
            %build statistics
            L_loc=length(Chapters(ch_i).Sections(sc_i).location_name);
            loc_stats.N_loc=L_loc;
            if stats_loc_counter == 0
                all_loc_stats=loc_stats;
            else
                all_loc_stats=structConcat(all_loc_stats,box_stats);
            end
            stats_loc_counter=stats_loc_counter+1;          
        end
        
        if L_et>0
         disp(['   * ', ...
                   char(Chapters(ch_i).Sections(sc_i).story_name), ....
                   '(', num2str(box_stats.N_box),'/',num2str(N_art),')']);
        else
         disp(['   * ', ...
                   char(Chapters(ch_i).Sections(sc_i).story_name),...
                   '(', num2str(0),'/',num2str(N_art),')']);
        end
        chapterboxcount=chapterboxcount+L_et;
    end
    disp(' totals: ');
    disp([' - ',num2str(chapterboxcount),' stories']);
    disp([' - ',num2str(chapterartcount),' artworks']);
    if chapterboxcount>0
        disp([' ratio: ',num2str(round(chapterartcount/chapterboxcount)),' works/story']);
    end
    disp([' storypages(app.): ' num2str(round(chapterboxcount/7))]);
    disp([' artpages:        ' num2str(length(chapter_pagelist))]);
end
    
    all_story_stats_run1=all_story_stats;  %buffer storage
    all_box_stats_run1=all_box_stats;
end

function [timeslot,artwork_lines_primary,artwork_lines_secondary,story_stats]=get_extended_art_info(thistheme,PlacedPerPage,DB_props, max_page);
%this function builds a compact list of paintings descriptions for a given
%story. namelist=thistheme.artworks_names;
namelist=thistheme.artworks_names;
artwork_lines_primary=[];
artwork_lines_secondary=[];
timeslot=[];
LN=length(namelist);
story_stats=struct(...
    'N_art',0,...
    'total_length',0,...
    'area',0,...
    'N_sales',0,...
    'list_place',cell(1),...
    'list_name',cell(1),...
    'list_shelve_time',NaN);
if LN>0
    firstwork=char(namelist{1});
    %firstwork=clean_artname(firstwork, thistheme);
    firstdate=firstwork(1:10);
    firstdate=clean_date(firstdate);   
    lastwork=char(namelist{LN});
    lastdate=lastwork(1:10);
    lastdate=clean_date(lastdate);   
    timeslot=Replace_underscores([' van ', firstdate, ' tot ', lastdate]);
    artwork_lines_primary=[]; %line
    %first, find the figure numbers for this page
    fig_nos_per_page=[];
    page_nos_per_page=[];
    
    %% collect figure numbers and sort them
    for ii=1:LN
        idx1=find(strcmp(namelist{ii}, PlacedPerPage.NameList));
        if ~isempty(idx1)
            fig_nos_per_page(ii,1)=PlacedPerPage.FigNos_num(idx1);
            page_nos_per_page(ii,1)=PlacedPerPage.PageNos_num(idx1);
        else
            fig_nos_per_page(ii,1)=NaN; %not placed
            page_nos_per_page(ii,1)=NaN;
        end
    end
    fullfigno=page_nos_per_page+fig_nos_per_page/1000;
    [total_sorted,listorder]=sort(fullfigno);
    
    %% build the text lists, note that numbers get sorted
    for ii_nonsort=1:LN
        ii=listorder(ii_nonsort);
        artname=char(namelist{ii}); 
        artname_short=artname(12:end-4);
        artname_short=clean_artname(artname_short, thistheme);
        artname_date=Replace_underscores(artname(1:7));
        
        %get figure number (it can be empty)
        idx1=find(strcmp(namelist{ii}, PlacedPerPage.NameList));
        
        artname_figno=char(PlacedPerPage.PageIndices(idx1));
        page_no=round(str2num(artname_figno));
        if page_no<=max_page  %cut last partial page if wished
            
            %% get DB properties 
            %add to text filed or to stats
            idx2=find(strcmp(namelist{ii}, DB_props.FileNames));     
            DB_props_thisart=structAdapt(DB_props,idx2);

            if DB_props_thisart.Length>25
                type_of_art='primary';
            else
                type_of_art='secondary';
            end
            width=num2str(DB_props_thisart.Length);
            height=num2str(DB_props_thisart.Height);
            tech=clean_technique(char(DB_props_thisart.Technique));

            area=DB_props_thisart.Length*DB_props_thisart.Height/100/100;
            sold=1.0*strcmp(DB_props_thisart.Sold, 'y');          
            story_stats.pages=sort(unique(page_nos_per_page));
            story_stats.N_art=LN;
            story_stats.total_length=story_stats.total_length+DB_props_thisart.Length/100;
            story_stats.area=story_stats.area+area;
            story_stats.N_sales=story_stats.N_sales+sold;
            story_stats.list_place=[story_stats.list_place ;
                                      DB_props_thisart.Place];
            story_stats.list_name= [story_stats.list_name;
                                      DB_props_thisart.FileNames];
            if sold
                story_stats.list_shelve_time(ii,1)=DB_props_thisart.WhenSold-DB_props_thisart.When;
            else
                story_stats.list_shelve_time(ii,1)=NaN;
            end
            
            switch type_of_art
                case 'primary' 
                    if 0
                    catline_1=Replace_underscores(['Cat.Fig.', artname_figno,blanks(1) ,'"',artname_short,'"',blanks(1), ...
                     tech,blanks(1), width, 'x',height,'cm', blanks(1),...
                     '(',artname_date,');',blanks(1)]);
                    else
                     catline_1=Replace_underscores([artname_figno,blanks(1)]);
                    end
                    artwork_lines_primary=[artwork_lines_primary ,catline_1];
                case 'secondary'
                    if 0
                    catline_2=Replace_underscores(['Cat.Fig.', artname_figno,blanks(1) ,'"',artname_short,'"', ...
                        ';',blanks(1)]);
                    else
                        catline_2=Replace_underscores([artname_figno,blanks(1)]);
                    end
                    artwork_lines_secondary=[artwork_lines_secondary ,catline_2];
                    
                    
            end
        end
    end
    artwork_lines_primary=artwork_lines_primary(1:end-2);
    artwork_lines_secondary=artwork_lines_secondary(1:end-2); 
end

function display_statistics_text(all_story_stats,all_box_stats,DB_fullstats,catalogus_name); 
     %% (statistics from full database
    disp(['Totaal:', num2str(DB_fullstats.N_pics) ...
           ' beelden, gemaakt in ',num2str(DB_fullstats.N_places),' verschillende oorden, met ',...
           num2str(DB_fullstats.N_techs),' verschillende technieken. ']);
    disp(['Daarvan zijn er ', num2str(DB_fullstats.N_free) ...
           ' uit vrije wil en ',num2str(DB_fullstats.N_school),' op diverse cursussen en kunstscholen gemaakt. ']);
    disp('Kwaliteit: ') ;
    disp(['    ontoonbaar(<4): ', num2str(DB_fullstats.N_failures)]) ;
    disp(['    matig     (<6): ', num2str(DB_fullstats.N_poor)]) ;
    disp(['    toonbaar  (>=6): ', num2str(DB_fullstats.N_okay)]) ;
    disp(['    goed      (>=8): ', num2str(DB_fullstats.N_good)]) ;
 

    
    %% (statistics from current catalogue)
    N_art_total=nansum(all_story_stats.N_art);
    N_art_sales=nansum(all_story_stats.N_sales);
    N_art_perc=round(N_art_sales/N_art_total*100);    
    N_box_total=nansum(all_box_stats.N_box);
    N_places=length(unique(all_story_stats.list_place));
    %sales statisticsperiode
    
    ix=find(~isnan(all_story_stats.list_shelve_time));
    shelftime=all_story_stats.list_shelve_time(ix);
    Le0=length(shelftime);
    Le1=length(find(shelftime<1));
    shelf0perc=round(Le1/Le0*100);    
    %write them
 
    disp(['Geselecteerd: ',...
           num2str(N_art_total) ...
           ' kunstwerken met een gezamenlijke lengte van '...
           , num2str(round(nansum(all_story_stats.total_length))), ' meter ' ...
           'en een totale oppervlakte van ' ...
          num2str(round(nansum(all_story_stats.area))), ' m2,'...
          ' gemaakt op ',num2str(N_places),' verschillende lokaties.']);
    disp(['Verkocht ten tijde van deze afdruk (', catalogus_name, '): '...
         num2str(N_art_sales) ...
         '(',num2str(N_art_perc),'%). ']); 
     disp(['Van deze verkopen vond ',num2str(shelf0perc),'% binnen een jaar van het maken plaats.']);
     disp(['Bij '...
         num2str(nansum(all_box_stats.N_box)) ...
         ' werken hoort een kort verhaal.']);
  
       
    function DB_fullstats=analyze_DB(DB_props);
    %get some overview stats
    techniques=sort(unique(DB_props.Technique));
    places=sort(unique(DB_props.Place));
    schools=find(strcmp(DB_props.Place, 'Les'));
    freeworks=find(~strcmp(DB_props.Place, 'Les'));
    
    Ranking=DB_props.Ranking;
    failures=length(find(DB_props.Ranking<4));
    poor=length(find((DB_props.Ranking>=4)&(DB_props.Ranking<6)));
    okay=length(find((DB_props.Ranking>=6)&(DB_props.Ranking<8)));
    good=length(find(DB_props.Ranking>=8));
    
    binax=[0:0.33:10];
    rankhist=hist(Ranking, binax);
    bar(binax, rankhist);
    
    

    
    DB_fullstats.N_pics=length(DB_props.Technique);
    DB_fullstats.N_free=length(freeworks);
    DB_fullstats.N_school=length(schools);   
    DB_fullstats.N_failures=failures;
    DB_fullstats.N_poor=poor;
    DB_fullstats.N_okay=okay;
    DB_fullstats.N_good=good;
    DB_fullstats.N_places=length(places);
    DB_fullstats.N_techs=length(techniques);
        
   
  function set_up_diary(catalogus_name, drukdatum, bookdir, initval)
    %%starting formats Latex
    formatOut = 'mmmm dd yyyy HH_MM_SS_AM';
    switch initval.style
        case 'catalogue' 
            diary([bookdir,'A101_',initval.cataloguename ,'_',datestr(now,formatOut),'_stats.txt']);  
    end
    

        
  