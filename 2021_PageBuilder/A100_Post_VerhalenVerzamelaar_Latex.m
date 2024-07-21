function A100_Post_VerhalenVerzamelaar_Latex(last_saved_path,initval)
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
        bookdir=[photoprintdir, initval.cataloguename '\Catalogue_Book_All_madeJuly_21_2024_18_48\'];
        last_saved_path=bookdir;
    case 2
        catname='Book_Klad';  %first book!
%         versionname='Catalogus XXX';
%         themename='catalogue'; 
%         initval=A001_Get_initvals(catname,versionname,themename);
%         initval.cataloguename='Book_Klad';
%         initval.collect.specify_context_per_work='columns_All';
%         photoprintdir=swap_path('Dropbox\JK_Art_recent\Continuous\matlab_art_output\2021_Verhalen\Output\');
%         bookdir=[photoprintdir,  initval.cataloguename '\Catalogue_Book_All_madeNovember_20_2023_23_27\'];
%         last_saved_path=bookdir;
end
else
     bookname=initval.cataloguename;
     bookdir=last_saved_path;    
end

% paths to photoprint output to use
%catalogus_name=initval.versionname;
catalogus_name='Alles';
drukdatum='\date{November 2023}';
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
[~, ~,DB_props_excel]=fetch_entries_book_art(catnumbers,catstrings, initval);
load([initval.outpath 'ImageProps.mat'],'DB_props');

%DB_props = rmfield(DB_props,{'TypesAvailable','Statustypes'});  %just a hack
[DB_fullstats_exc,PG_fullstats] = analyze_DB(DB_props_excel,PlacedPerPage);

%% get illustrations
[Illu_num,Illu_list]=xlsread(strcat(Illu_pth,Illu_xls));

%% first, we run a 'diagnosis' run to get statistics, then the actual text-building is done
for run_no=1:2
switch run_no
    case 1, run_diary =0;
    case 2, run_diary =1;
end   
if run_diary 
    set_up_Latex(catalogus_name, drukdatum, bookdir, initval); 
end


%% 2) walk the themes
% per chapter and per section, we may list a context intro, 
%the anecdotical stories for art and extras, then references (page and fig
%no) for artwork, locations, easels
stats_story_counter=0;
stats_box_counter=0;
stats_loc_counter=0;

[~,L_Chapt]=size(Chapters);
for ch_i=1:L_Chapt
    thischapter=['\chapter{', char(Chapters(ch_i).Name), '}'];
     disp(thischapter);  
     disp(' ');   
    L_sections=length(Chapters(ch_i).Sections);
    for sc_i=1:L_sections 
        %% 1) write the context story
        ctxstorysource=swap_path(Chapters(ch_i).Sections(sc_i).story_path);    
        this_section=['\section{', char(Chapters(ch_i).Sections(sc_i).story_name), '}'];               
        if run_diary
            disp(this_section);  disp(' '); 
            ctx_name=char(Chapters(ch_i).Sections(sc_i).story_filename);           
            display_filetext_lines(ctxstorysource);           
            if initval.artdesign.text_include_illustrations
                check_and_insert_graphics(ctx_name,Illu_list,Illu_num);
            end
            %%add statistics to this specific section
            if strcmp(this_section, '\section{De liefde voor het getal}' )
                disp('\\');
                display_statistics_text(all_story_stats_run1,all_box_stats_run1,DB_fullstats_exc, PG_fullstats, catalogus_name);                
            end
            disp('\\'); 
            disp('\\'); 
        end
            
        %% 2) build and display the box texts
        if isfield(Chapters(ch_i).Sections(sc_i), 'boxtext_names')          
             L_et=length(Chapters(ch_i).Sections(sc_i).boxtext_names);
            %build statistics
            box_stats.N_box=L_et;    
            if stats_box_counter == 0
                all_box_stats=box_stats;
            else
                all_box_stats=structConcat(all_box_stats,box_stats);
            end
            stats_box_counter=stats_box_counter+1; 
            %build text
             for jj=1:L_et 
                thistheme=Chapters(ch_i).Sections(sc_i);
                thisartwork=Chapters(ch_i).Sections(sc_i).boxtext_names{jj};
                box_artline=make_single_art_line(thisartwork,thistheme,PlacedPerPage,DB_props);               
                box_text_name=char(Chapters(ch_i).Sections(sc_i).boxtext_names{jj});
                box_text_dir=char(Chapters(ch_i).Sections(sc_i).boxtext_paths{jj});
                box_text_title=char(Chapters(ch_i).Sections(sc_i).boxtext_titles{jj});                
                boxstorysource=swap_path([box_text_dir, '\',box_text_name]);                          
                if run_diary
                    if initval.artdesign.use_story_frames
                        disp('\begin{mdframed}[style=MyFrame]');
                    end
                    disp('\begin{small}');
                    disp(['\textbf{' box_text_title '}']);

                    if ~initval.artdesign.use_story_frames
                        LBX=length(box_text_title);
                        rule_cm=calc_title_line(LBX); 
                        disp(['\noindent\rule{' rule_cm 'cm}{0.4pt}']);
                    end
                    disp('\\');
                    
                    display_filetext_lines(boxstorysource);
                    disp('\\');
                    workname=Replace_underscores(box_artline);                   
                    disp(['\textit{' workname '}']);
                    disp('\\');             
                    disp('\end{small}');
                    if initval.artdesign.use_story_frames
                        disp('\end{mdframed}');
                    end
                    disp('\\');
                    disp('\\');
                    if initval.artdesign.text_include_illustrations
                        check_and_insert_graphics(box_text_name,Illu_list,Illu_num);
                    end
                end
             end
        end 
      
       if run_diary, disp('\begin{footnotesize}'); end
        %% 3) write one or more captions of the extra figures
        if isfield(Chapters(ch_i).Sections(sc_i),'extras_names')
            captionlist=Chapters(ch_i).Sections(sc_i).extras_names;
            thistheme=Chapters(ch_i).Sections(sc_i);
            caption_list=build_extra_captions(captionlist,thistheme,PlacedPerPage);
            L_cp=length(caption_list);   
            if run_diary
               for jj=1:L_cp  
                    disp(Replace_underscores(char(caption_list{jj})));     
                    disp('\\'); 
               end  
                disp('\\'); 
                %disp('\\'); 
            end
        end
  
        %% 4) collect and write the artwork
         if isfield(Chapters(ch_i).Sections(sc_i),'artworks_names')
            [timeslot,artwork_lines_primary,artwork_lines_secondary,story_stats]=get_extended_art_info(Chapters(ch_i).Sections(sc_i),PlacedPerPage,DB_props, max_page,initval);                                                
            %collect statistics
            if stats_story_counter == 0
                all_story_stats=story_stats;
            else
                all_story_stats=structConcat(all_story_stats,story_stats);
            end
            stats_story_counter=stats_story_counter+1;
            
            if run_diary                
                %disp('\begin{flushleft}');
                if ~isempty(artwork_lines_primary)
                    disp('\textbf{grote werken:}');
                    disp(artwork_lines_primary); 
                end
                
                if ~isempty(artwork_lines_secondary)
                    if isempty(artwork_lines_primary)
                        disp('\\');  
                        disp('\textbf{kleine werken:}');  
                    else
                        disp('\textbf{kleine werken:}');  
                    end
                    disp(artwork_lines_secondary);                   
                else
                    disp('\\');
                end
               %disp(['\textbf{periode:}' , timeslot]); 
               %disp('\\');
             end
         end
                 
         %% 5 write the easels 
        if 0&isfield(Chapters(ch_i).Sections(sc_i), 'easel_name')
            easel_lines=make_list2lines(Chapters(ch_i).Sections(sc_i).easel_name);
            if length(easel_lines)>0 && run_diary
                disp('\textbf{gemaakt met:}');
                disp(easel_lines); 
                disp('\\');
            end
        end       
        if run_diary, disp('\end{footnotesize}'); end
        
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
            %(disabled) show location pictures
            if 0 && run_diary
                disp('lokatiefotos:');    
                disp(char(Chapters(ch_i).Sections(sc_i).location_name));
                disp('');
            end
        end
    end
    if ~initval.artdesign.text_art_end_of_book
        sel=find(PagesPerChapter(:,1)==ch_i);
        if ~isempty(sel) && run_diary
            thesepages=PagesPerChapter(sel,2);
            %graphics, local placement:           
            if initval.artdesign.merge_art_and_text && ~initval.artdesign.text_art_end_of_book 
                if initval.artdesign.text_N_columns>1
                    colstr2=numstr(initval.artdesign.text_N_columns);
                disp(['\end{multicols}{', colstr2, '}']);  
                end
                disp('\pagebreak');
                disp('\begin{center}');  
                for ix=1:length(thesepages)
                    thispage=thesepages(ix);
                    pagename=page_names(thispage).name;
                    disp(['\includegraphics[width=44cm]{' pagename '}']);
                    
                end
                disp('\end{center}');
                %disp('\pagebreak');
                if initval.artdesign.text_N_columns>1
                    disp(['\begin{multicols}{', colstr2, '}']); 
                end
            end
        end
    end
end
    
%% add graphics
    if run_diary
        colstr2=num2str(initval.artdesign.text_N_columns);
        disp(['\end{multicols}{', colstr2, '}']);     
        if initval.artdesign.text_art_end_of_book && initval.artdesign.merge_art_and_text
            disp('\begin{center}');       
            thischapter=['\chapter{', 'Afbeeldingen', '}'];
            disp(thischapter); 
            disp('\pagebreak');
            for pgi=1:N_pages
                pagename=page_names(pgi).name;
                %pagename=['Jacob_Kers_Cat_Book_All_page' num2str(pgi, '%03.0f') '.jpg'];
                disp(['\includegraphics[width=37cm]{' pagename '}']);
            end
            disp('\end{center}');
        end
        
        
 %% close the text document       
        %disp('\end{landscape}');
        disp('\end{document}');
        diary off;
    end
    all_story_stats_run1=all_story_stats;  %buffer storage
    all_box_stats_run1=all_box_stats;
end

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
typo='line';
name_lines=[];
LN=length(namelist);
if LN>0
    cols=2;
    rws=ceil(LN/cols);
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
switch typo
    case 'line', name_lines=name_lines(1:end-1);
 end

function name_lines=build_extra_captions(namelist,thistheme,PlacedPerPage);
%this function builds a column-style list of extras_captions
L_th=length(thistheme.story_code);
name_lines=[];
LN=length(namelist);
if LN>0
    for ii=1:LN
        artname=char(namelist{ii}); 
        %get figure number
        idx1=find(strcmp(artname, PlacedPerPage.NameList));
        artname_figno=char(PlacedPerPage.PageIndices(idx1));
        artname_short=['Fig.', artname_figno,blanks(1), artname(1:end-4)];
        artname_short=Replace_underscores(artname_short);
        name_lines{ii}=artname_short;    
    end
end

function artwork_lines=make_single_art_line(artcellname,thistheme,PlacedPerPage,DB_props);
%this function builds a  description for a given painting name
%story; includes cleaning
artname=char(artcellname);
artname=[artname(1:end-4) '.jpg'];  %force the jpg extension
artname_short=artname(12:end-4);
artname_short=clean_artname(artname_short, thistheme);
artname_date=Replace_underscores(artname(1:7));
%get figure number
idx1=find(strcmp(artname, PlacedPerPage.NameList));
artname_figno=char(PlacedPerPage.PageIndices(idx1));
%get DB properties
idx2=find(strcmp(artname, DB_props.FileNames));     
DB_props_thisart=structAdapt(DB_props,idx2);
width=num2str(DB_props_thisart.Length);
height=num2str(DB_props_thisart.Height);
tech=char(DB_props_thisart.Technique);
artwork_lines=Replace_underscores(['Fig.', artname_figno,blanks(1) ,'"',artname_short,'"',blanks(1), ...
tech,blanks(1), width, 'x',height,'cm', blanks(1),...
'(',artname_date,')']);


function [timeslot,artwork_lines_primary,artwork_lines_secondary,story_stats]=get_extended_art_info(thistheme,PlacedPerPage,DB_props, max_page, initval);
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
        artname_short=clean_artname(artname_short);  %general
        artname_short=clean_artname(artname_short, thistheme);  %in context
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
            %check here the type of artwork: is it long, is it good?
            if DB_props_thisart.Length>25  %long
                type_of_art='primary';
            else
                type_of_art='secondary';
            end
            %smaller ones:
            if DB_props_thisart.Lanes_to_cover<1
                if DB_props_thisart.Lanes_to_cover==0.5 && DB_props_thisart.AspectRatio>3 %(0.5&long)
                    type_of_art='secondary'; 
                else 
                    type_of_art='ghost';
                end
                if DB_props_thisart.Lanes_to_cover==0.25 %(0.25,too small to mention)
                    type_of_art='ghost';
                end
            end
            width=num2str(DB_props_thisart.Length);
            height=num2str(DB_props_thisart.Height);
            tech=clean_technique(char(DB_props_thisart.Technique));

            area=DB_props_thisart.Length*DB_props_thisart.Height/100/100;
            sold=1.0*strcmp(DB_props_thisart.Sold, 'y');          
            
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
                    if initval.artdesign.use_full_filenames_in_text
                    catline_1=Replace_underscores(['Fig.', artname_figno,blanks(1) ,'"',artname_short,'"',blanks(1), ...
                     tech,blanks(1), width, 'x',height,'cm', blanks(1),...
                     '(',artname_date,');',blanks(1)]);
                    else
                     catline_1=Replace_underscores([artname_figno,blanks(1)]);
                    end
                    artwork_lines_primary=[artwork_lines_primary ,catline_1];
                case 'secondary'
                    if initval.artdesign.use_full_filenames_in_text
                    catline_2=Replace_underscores(['Fig.', artname_figno,blanks(1) ,'"',artname_short,'"', ...
                        ';',blanks(1)]);
                    else
                        catline_2=Replace_underscores([artname_figno,blanks(1)]);
                    end
                    artwork_lines_secondary=[artwork_lines_secondary ,catline_2];
                case 'ghost'
                    dum=1;
                    %nothing is added
            end
        end
    end
    artwork_lines_primary=artwork_lines_primary(1:end-2);
    artwork_lines_secondary=artwork_lines_secondary(1:end-2); 
end

function display_statistics_text(all_story_stats,all_box_stats,DB_fullstats,PG_fullstats, versionname); 
     %% (statistics from full database
    disp(['In totaal bevat mijn archief ten tijde van deze druk ', num2str(DB_fullstats.N_pics) ...
           ' beelden, gemaakt in ',num2str(DB_fullstats.N_places),' verschillende oorden, met ',...
           num2str(DB_fullstats.N_techs),' verschillende technieken. ']);
    disp(['Daarvan zijn er ', num2str(DB_fullstats.N_free) ...
           ' uit vrije wil en ',num2str(DB_fullstats.N_school),' op diverse cursussen en kunstscholen gemaakt. ']);
    disp(['Van al deze werken vind ik ', num2str(DB_fullstats.N_failures) ...
           ' slecht en ',num2str(DB_fullstats.N_poor),' matig. ']);
     disp(['Daarnaast vind ik er ', num2str(DB_fullstats.N_okay) ...
           ' toonbaar en ',num2str(DB_fullstats.N_good),' zelfs goed. ']);
       disp('\\');
    disp('\\'); 
    
    
    %% (statistics from current catalogue)
    N_art_total=nansum(all_story_stats.N_art);
    N_art_sales=nansum(all_story_stats.N_sales);
    N_art_perc=round(N_art_sales/N_art_total*100);    
    N_box_total=nansum(all_box_stats.N_box);
    N_places=length(unique(all_story_stats.list_place));
    
    ix=find(~isnan(all_story_stats.list_shelve_time));
    shelftime=all_story_stats.list_shelve_time(ix);
    Le0=length(shelftime);
    Le1=length(find(shelftime<1));
    shelf0perc=round(Le1/Le0*100);    
    %write them   
    disp('\\');
    disp(['In deze catalogus staat dus bijna alles: ',...
           num2str(N_art_total) ...
           ' kunstwerken met een gezamenlijke lengte van '...
           , num2str(round(nansum(all_story_stats.total_length))), ' meter ' ...
           'en een totale oppervlakte van ' ...
          num2str(round(nansum(all_story_stats.area))), ' m2,'...
          ' gemaakt op ',num2str(N_places),' verschillende lokaties.']);
    disp(['Daarvan zijn er ten tijde van deze afdruk (', versionname, '), '...
         num2str(N_art_sales) ...
         ' verkocht (',num2str(N_art_perc),'\%). ']); 
     disp(['Van deze verkopen vond ',num2str(shelf0perc),'\% binnen een jaar van het maken plaats.']);
     disp(['Bij '...
         num2str(nansum(all_box_stats.N_box)) ...
         ' werken hoort een kort verhaal.']);
    disp('\\');   
    disp('\\');    
    disp(['Verder is dit boek verluchtigd met ',num2str(PG_fullstats.N_placed_locs) ...
           ' fotos van het werk in uitvoering en nog ', num2str(PG_fullstats.N_placed_extra) ...
           ' extra informatieve panelen. Tenslotte zijn nog  ', num2str(PG_fullstats.N_placed_deco) ...
           ' schetsboek-krabbels gebruikt als navulling voor de hoofdstukken.', ...
           ' Bij elkaar zijn dat ', num2str(PG_fullstats.N_placed_total), ' plaatjes.']);
       disp('\\');   
    disp('\\'); 
  
    function [DB_fullstats,PG_fullstats]=analyze_DB(DB_excel_props,PlacedPerPage);
    %get some overview stats
    isart=find(~strcmp(DB_excel_props.Type, 'No_field'));
    techniques=sort(unique(DB_excel_props.Technique(isart)));
    places=sort(unique(DB_excel_props.Place(isart)));
    schools=find(strcmp(DB_excel_props.Place(isart), 'Les'));
    freeworks=find(~strcmp(DB_excel_props.Place(isart), 'Les'));

    failures=length(find(DB_excel_props.Ranking(isart)<4));
    poor=length(find((DB_excel_props.Ranking(isart)>=4)&(DB_excel_props.Ranking(isart)<6)));
    okay=length(find((DB_excel_props.Ranking(isart)>=6)&(DB_excel_props.Ranking(isart)<8)));
    good=length(find(DB_excel_props.Ranking(isart)>=8));

    
    DB_fullstats.N_pics=length(DB_excel_props.Technique(isart));
    DB_fullstats.N_free=length(freeworks);
    DB_fullstats.N_school=length(schools);   
    DB_fullstats.N_failures=failures;
    DB_fullstats.N_poor=poor;
    DB_fullstats.N_okay=okay;
    DB_fullstats.N_good=good;
    DB_fullstats.N_places=length(places);
    DB_fullstats.N_techs=length(techniques);
    
    PG_fullstats.N_placed_total=length(PlacedPerPage.TypeList);
    PG_fullstats.N_placed_art=length(find(strcmp(PlacedPerPage.TypeList,'A')==1));
    PG_fullstats.N_placed_locs=length(find(strcmp(PlacedPerPage.TypeList,'L')==1));
    PG_fullstats.N_placed_extra=length(find(strcmp(PlacedPerPage.TypeList,'X')==1));
    PG_fullstats.N_placed_deco=length(find(strcmp(PlacedPerPage.TypeList,'D')==1));
    dum=1;
    
    
    
    
  function set_up_Latex(catalogus_name, drukdatum, bookdir, initval)
    %%starting formats Latex
    formatOut = 'mmmm dd yyyy HH_MM_SS_AM';
    switch initval.style
        case 'catalogue' 
            diary([bookdir,'A100_Latex_',initval.cataloguename , '_',datestr(now,formatOut),'.txt']);
            if initval.artdesign.merge_art_and_text
                disp('\documentclass[twoside,openright]{report}');  
                if initval.artdesign.AspectRatioImage==1.66
                    disp('\geometry{papersize={460mm,260mm}, left=10mm,top=10mm, right=10mm}');
                end
                 if initval.artdesign.AspectRatioImage==1.4142
                    disp('\geometry{a3paper, landscape, margin=1in}');
                end
            else
                disp('\documentclass[oneside]{book}')
            end
            disp('\usepackage{layout}');
            disp('\usepackage[paperheight=25cm,paperwidth=48cm,top=1in,bottom=2.5cm,right=2.5cm,left=2.5cm,heightrounded]{geometry}');
            disp('\usepackage[utf8]{inputenc}');  
            disp('\usepackage[framemethod=TikZ]{mdframed}');            
            disp('\usepackage{geometry}');
            disp('\usepackage{multicol}');
            disp('\usepackage{graphicx}');
            disp('\graphicspath{ {./B_beeldbladen/} {./A_text_illustraties/}}');
            disp('\setlength{\columnsep}{1cm}');
            disp(['\title{\Huge ',initval.versionname, ': ', catalogus_name,'}']);           
            disp('\author{\Large Jacob Kerssemakers }');
            disp(drukdatum);
            disp('\renewcommand*\contentsname{Inhoud}');
            disp('\renewcommand*\chaptername{Hoofdstuk}');
            disp('\usepackage{natbib}');
            disp('\usepackage{graphicx}');
            disp('\usepackage{babel}');
            %disp('\setdefaultlanguage{dutch}');
            disp('\begin{document}');
            %disp('\begin{landscape}');
            disp('\maketitle');
            if initval.artdesign.content_N_columns>1
                colstr1=num2str(initval.artdesign.content_N_columns);
                disp(['\begin{multicols}{', colstr1, '}']);
            end
            disp('\tableofcontents');
            if initval.artdesign.content_N_columns>1 
                disp('\end{multicols}'); 
            end
            disp('\pagebreak');
            if initval.artdesign.text_N_columns>1
                colstr2=num2str(initval.artdesign.text_N_columns);
                disp(['\begin{multicols}{', colstr2, '}']);
            end
            disp('\renewcommand*\chaptername{Hoofdstuk}');
            disp('');
            disp('\mdfdefinestyle{MyFrame}{%');
            disp('linecolor=black,');   
            disp('outerlinewidth=0.25pt,');
            disp('roundcorner=5pt,');
            disp('innertopmargin=\baselineskip,');
            disp('innerbottommargin=\baselineskip,');
            disp('innerrightmargin=10pt,');
            disp(' innerleftmargin=10pt,');   
            %disp('backgroundcolor=gray!50!white}');    
            disp('backgroundcolor=white}');
            %disp('\begin{multicols}{2}');
            
        
        case 'card'
            diary([bookdir,'A100_Latex_',initval.cataloguename , '_',datestr(now,formatOut),'.txt']);
            disp('\documentclass[oneside]{book}');
            disp('\usepackage[utf8]{inputenc}');
            disp('\usepackage[framemethod=TikZ]{mdframed}');
            %disp('\usepackage{lscape}');
            %disp('\usepackage{multicol}');
            disp('\setlength{\columnsep}{1cm}');
            disp(['\title{\Huge ',catalogus_name,'}']);
            disp('\author{\Large Jacob Kerssemakers }');
            disp(drukdatum);
            disp('\renewcommand*\contentsname{Inhoud}');
            disp('\renewcommand*\chaptername{Hoofdstuk}');
            disp('\usepackage{natbib}');
            disp('\usepackage{graphicx}');
            disp('\usepackage{babel}');
            %disp('\setdefaultlanguage{dutch}');
            disp('\begin{document}');
            %disp('\begin{landscape}');
            disp('\maketitle');
            disp('\tableofcontents');
            %disp('\newpage');
            disp('\renewcommand*\chaptername{Hoofdstuk}');
            disp('');
            disp('\mdfdefinestyle{MyFrame}{%');
            disp('linecolor=black,');   
            disp('outerlinewidth=0.25pt,');
            disp('roundcorner=5pt,');
            disp('innertopmargin=\baselineskip,');
            disp('innerbottommargin=\baselineskip,');
            disp('innerrightmargin=10pt,');
            disp(' innerleftmargin=10pt,');   
            %disp('backgroundcolor=gray!50!white}');    
            disp('backgroundcolor=white}');
            %disp('\begin{multicols}{2}');
    end
    
    function rule_cm=calc_title_line(L_boxtitle);
        switch 3 
            case 1    %original: 1column A4 standing
                rule_cm=num2str(12-(round(0.21*L_boxtitle)));
            case 2    %V06: A3, 4 cols
                rule_cm=num2str(8-(round(0.21*L_boxtitle)));
            case 3    %V07: A$, 2 columns
                rule_cm=num2str(7-(round(0.21*L_boxtitle)));
        end
        
    function check_and_insert_graphics(box_text_name,Illu_list,illu_widths);
              has_illu=find(strcmp(box_text_name, Illu_list(:,2))) ;
              if ~isempty(has_illu)
                  illuname=char(Illu_list(has_illu,1));
                  illu_cm=(illu_widths(has_illu-1));  %due to header...
                  disp('\\');
                  disp('\begin{center}');
                  disp(['\includegraphics[width=', num2str(illu_cm) , 'cm]{'...
                      illuname '}']);
                  disp('\end{center}');
                  disp('\\');
                  dum=1;
              end