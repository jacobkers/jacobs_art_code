function A000_Pre_VerhalenVerzamelaar(initval)
%this function builds a placelist of images from
%1) 'themelist': stories by label 'Ctx'
%2) art belonging to that story 'A'
%3) locations per artwork ('L', direct name link)
%4) easel  or other 'bouwsel' per artwork ('B')
%5) extras per related project ('P')

%it outputs a raw order of images
%with name & location and type (A,L,X)

%How to set things up:
%1 find project or dir
%2 write a text file named 'Ctx_[Zut20]' with [] the context code. Keep it
%preferably within a project archive
%3 add this context code to the works in de DB excel
%3a and to the excel: Jacob Kerssemakers Verhalen overzicht
%4 add the used easels to these works
%4a and (if not before) to the excel: Jacob Kerssemakers Ezels overzicht
%5 choose some 'location pics and add the corresponding artwork name to it,
%fllowed by an underscore (to distinguish it form the original). For
%example, replace the letters 'imag'
%6 optional: add context code to nice extra files in project dir

if strcmp(initval.collect.collector, 'type_Book')
    CatName=initval.cataloguename;

    %% 1) links
    %close all;
    curpth=pwd; cd ..; cd 'tools\';, addpath(pwd); cd(curpth);
    myArtspace=initval.myArtspace;

    %% get all info
    %read and pre-organize art properties
    [catnumbers,catstrings]=xlsread(strcat(myArtspace.DB_pth,myArtspace.DB_xls));
    [~, ~,art_entries]=fetch_entries_book_art(catnumbers,catstrings, initval);

    %adapt context code where needed
    art_entries=Context_adaptor(art_entries,initval);
    
    
    %read properties from other types
     %load story info from correct sheet   
    [all_story_entries_num,all_story_entries_txt]=xlsread(strcat(curpth,  '\Book_texts\',myArtspace.Story_xls), CatName);
    [all_box_entries_num,all_box_entries_txt]=xlsread([myArtspace.DB_txt_pth,'box_list.xlsx']);
    [all_box_info, names2use]=get_all_box_info(all_box_entries_num,all_box_entries_txt, initval);
    [all_extras_entries_num,all_extras_entries_txt]=xlsread(strcat(myArtspace.DB_pth,myArtspace.DB_extras_xls),'Extras');
    [~,all_eazel_entries]=xlsread(strcat(myArtspace.DB_pth,myArtspace.DB_extras_xls),'Ezels');
    [Chapters, init_chapter]=build_book_from_excel(all_story_entries_num,all_story_entries_txt); 
    curpth=pwd;


    %% 2) First loop; walk the themes
    [~,L_chapter]=size(init_chapter);
    for ch_i=1:L_chapter
        disp(ch_i); pause(0.01);
        L_sections=length(init_chapter(ch_i).sectionlist);
        N_chap_art=0;
        for sc_i=1:L_sections
        %disp(L_sections-sc_i); pause(0.3);
        context_code=char(init_chapter(ch_i).sectionlist{sc_i}); 
        %% 1) get contextcode - related story
        % a (main) story always has an associated directory.  This can be a
        % general directory shared with more stories OR a project directory.
        this_story_info=get_story_info(context_code,all_story_entries_txt,all_story_entries_num,myArtspace);
        scrollpath=[myArtspace.ImageSourcePath char(this_story_info.prepath), '\', char(this_story_info.project), '\'];
        cd(scrollpath); story_source=dir(['Ctx_' context_code '*.txt']); cd(curpth);
        ptf=[story_source.folder '\' story_source.name];
        Chapters(ch_i).Sections(sc_i).story_code=context_code;
        Chapters(ch_i).Sections(sc_i).story_color=this_story_info.color;
        Chapters(ch_i).Sections(sc_i).story_name=this_story_info.titel;
        Chapters(ch_i).Sections(sc_i).story_filename=this_story_info.file;
        Chapters(ch_i).Sections(sc_i).story_project=this_story_info.project;
        Chapters(ch_i).Sections(sc_i).story_path=ptf;
        Chapters(ch_i).Sections(sc_i).story_path_only=[story_source.folder '\'];


        %% 2) find selection of contextcode - related artworks
        story_artidx=get_artwork(CatName,art_entries,context_code,initval);
        cnt_art_pic=0;  %count art pictues
        cnt_loc_pic=0;  %count location pictures
        cnt_deco_pic=0;  %count location pictures 
        cnt_txt=0;    
        
        if ~isempty(story_artidx)
            story_artworks=art_entries.FileNames(story_artidx);
            N_art=length(story_artworks);
            %build the list
            Chapters(ch_i).Sections(sc_i).artworks_names=story_artworks;       
            Chapters(ch_i).Sections(sc_i).artworks_hasbox=repmat({0},N_art,1);        
            for ia=1:N_art
                N_chap_art=N_chap_art+1;
                Chapters(ch_i).Sections(sc_i).artworks_types{ia,1}='A';
                Chapters(ch_i).Sections(sc_i).artworks_paths{ia,1}=myArtspace.DB_art_pth;
            end
            for jj=1:N_art  %for each artwork       
                %% 2a get art_linked location pics; these pictures have same name included followed by an underscore
                % this should only be done for 1-laneres and up.
                nme=story_artworks{jj};  %pick a name from the list
                % collect location pics
                art_template=[nme(1:end-4) '_*'];  %pic, note the underscore
                thisLoc_pth=[myArtspace.Loc_pth, ' ', art_template(1:4), '\'];  %correct year
                loc_source=Scroll_ImageDirs(thisLoc_pth,art_template);
                [~,Wloc]=size(loc_source); %can be multiple and empty!
                for xd_i=1:Wloc
                    cnt_loc_pic=cnt_loc_pic+1;
                    Chapters(ch_i).Sections(sc_i).locations_names{cnt_loc_pic,1}=char(loc_source(xd_i).filname);
                    Chapters(ch_i).Sections(sc_i).locations_paths{cnt_loc_pic,1}=char(loc_source(xd_i).dirname);
                    Chapters(ch_i).Sections(sc_i).locations_types{cnt_loc_pic,1}='L';
                    Chapters(ch_i).Sections(sc_i).locations_hasbox{cnt_loc_pic,1}=0;
                end
                 %% 2b check if an get art_linked box story exists
                 sel=find(strcmp(nme,names2use)==1);
                 has_usable_box=~isempty(sel);           
                 Chapters(ch_i).Sections(sc_i).artworks_hasbox{jj,1}=1.0*has_usable_box;
                 if has_usable_box %a 'box' exists!'                   
                        cnt_txt=cnt_txt+1;
                        box_info=get_this_box_info(nme,all_box_entries_txt,myArtspace);
                        Chapters(ch_i).Sections(sc_i).boxtext_titles{cnt_txt,1}={char(box_info.titel)};
                        Chapters(ch_i).Sections(sc_i).boxtext_names{cnt_txt,1}={char(box_info.filename)};
                        Chapters(ch_i).Sections(sc_i).boxtext_paths{cnt_txt,1}={char(box_info.pathname)};
                 end
            end
            dum=1;
        end    

        %% 3) find contextcode - related non-artwork images, the 'extras'
        infoX=get_extras_info(context_code,all_extras_entries_txt,all_extras_entries_num,initval);
        %transfer properties for later use
        [N_extras,~]=size(infoX.extras_titles);        
        for ix=1:N_extras
            nme=infoX.extras_filenames{ix};
            Chapters(ch_i).Sections(sc_i).extras_types{ix,1}='X';
            Chapters(ch_i).Sections(sc_i).extras_names{ix,1}=nme; 
            Chapters(ch_i).Sections(sc_i).extras_paths{ix,1}=myArtspace.DB_extras_pth;
            Chapters(ch_i).Sections(sc_i).extras_titles{ix,1}=infoX.extras_titles{ix};               
            Chapters(ch_i).Sections(sc_i).extras_sourcepaths{ix,1}=infoX.sourcepathnames{ix};
            Chapters(ch_i).Sections(sc_i).extras_sourceprojects{ix,1}=infoX.sourceprojectnames{ix};
            Chapters(ch_i).Sections(sc_i).extras_lanes(ix,1)=infoX.lanes(ix);
            % check if a box story exists per x_work            
            sel=find(strcmp(nme,names2use)==1);
            has_usable_box=~isempty(sel);           
            Chapters(ch_i).Sections(sc_i).extras_hasbox{ix,1}=1.0*has_usable_box;
            if has_usable_box %a 'box' exists!'                   
                cnt_txt=cnt_txt+1;
                box_info=get_this_box_info(nme,all_box_entries_txt,myArtspace);
                Chapters(ch_i).Sections(sc_i).boxtext_titles{cnt_txt,1}={char(box_info.titel)};
                Chapters(ch_i).Sections(sc_i).boxtext_names{cnt_txt,1}={char(box_info.filename)};
                Chapters(ch_i).Sections(sc_i).boxtext_paths{cnt_txt,1}={char(box_info.pathname)};
            end
        end
        %% 3b extras: look for related decorations ('D'). 
        for ix=1:N_extras
            nme=infoX.extras_filenames{ix};
            % collect decoration pics"first specific, then general fillers
            thisXD_pth=swap_path(['Dropbox\', infoX.sourcepathnames{ix}, '\',infoX.sourceprojectnames{ix}, '\']);  %correct path    
            switch 2
               case 1
                    extras_template=[nme(1:end-4) '_*'];  %pic, note the underscore
               case 2
                   thisXD_pth=[thisXD_pth 'decoraties\'];
                   extras_template=['*.jpg'];  %pic, note the underscore
            end
            Xd_source=Scroll_ImageDirs(thisXD_pth,extras_template);
            [~,Wloc]=size(Xd_source); %can be multiple and empty!
            for xd_i=1:Wloc
                cnt_deco_pic=cnt_deco_pic+1;
                Chapters(ch_i).Sections(sc_i).Xdecorations_names{cnt_deco_pic,1}=char(Xd_source(xd_i).filname);
                Chapters(ch_i).Sections(sc_i).Xdecorations_paths{cnt_deco_pic,1}=char(Xd_source(xd_i).dirname);
                Chapters(ch_i).Sections(sc_i).Xdecorations_types{cnt_deco_pic,1}='D';
                Chapters(ch_i).Sections(sc_i).Xdecorations_hasbox{cnt_deco_pic,1}=0;
                Chapters(ch_i).Sections(sc_i).Xdecorations_lanes(ix,1)=1;
            end
        end
        %% 4 get general decorations at end of chapter(only when art pics were present)
        if sc_i == L_sections && N_chap_art>1
            endofchapter=1; 
        else
            endofchapter=0;
        end
        Chapters=storybuild_add_Decorations_general(Chapters,myArtspace,context_code,ch_i,sc_i, endofchapter);

        %% per story: get used easel 
        story_easels=sort(unique(art_entries.Easel(story_artidx)));
        easel_entries=get_easel_info(story_easels,all_eazel_entries);
        [we,~]=size(easel_entries.name);
        for ie=1:we
            Chapters(ch_i).Sections(sc_i).easel_name{ie,1}=char(easel_entries.name{ie});
            Chapters(ch_i).Sections(sc_i).easel_path{ie,1}=char(easel_entries.path{ie});
        end
        
        
        end
    end

    %% Second loop: textbuilding:
    %repeat, build textlog, show summary
    %setup log (that will serve as draft text output):
    clc;
    formatOut = 'mmmm dd yyyy HH_MM_SS_AM';
    diary([myArtspace.Outdir,CatName , '_',datestr(now,formatOut),'.txt']);   

    [~,L_Chapt]=size(Chapters);
    for ch_i=1:L_Chapt
        L_sections=length(Chapters(ch_i).Sections);
        for sc_i=1:L_sections
            %(handy to display when setting up new story:
                %disp(Chapters(ch_i).Sections(sc_i)) 
                %disp(Chapters(ch_i).Sections(sc_i).story_path)
            storyfilesource=Chapters(ch_i).Sections(sc_i).story_path;
            disp(' ');        
            disp(char(Chapters(ch_i).Sections(sc_i).story_name));  disp(' ');              
            display_filetext_lines(storyfilesource);          
            disp(' '); 
             if isfield(Chapters(ch_i).Sections(sc_i),'artworks_names')
                [timeslot,artwork_lines]=make_art_lines(Chapters(ch_i).Sections(sc_i).artworks_names);           
                disp(timeslot);                     disp(' ');
                disp(['werken: ' artwork_lines]);                disp(' '); 
             end
            if isfield(Chapters(ch_i).Sections(sc_i),'extras_names')
                extras_lines=make_list2lines(Chapters(ch_i).Sections(sc_i).extras_names);
            disp(['extras: ' extras_lines]);     
            disp(' '); 
            end
            if isfield(Chapters(ch_i).Sections(sc_i), 'boxtext_names')
                disp('toelichting:');
                L_et=length(Chapters(ch_i).Sections(sc_i).boxtext_names);
                for jj=1:L_et  
                    box_text_name=char(Chapters(ch_i).Sections(sc_i).boxtext_names{jj});
                    box_text_dir=char(Chapters(ch_i).Sections(sc_i).boxtext_paths{jj});
                    disp(box_text_name(1:end-4));
                    disp('');
                    boxstoryfilesource=[box_text_dir, '\',box_text_name];         
                    display_filetext_lines(boxstoryfilesource);
                end
            end
            if 0& isfield(Chapters(ch_i).Sections(sc_i), 'easel_name')
                easel_lines=make_list2lines(Chapters(ch_i).Sections(sc_i).easel_name);
                disp(['gemaakt met:' easel_lines]);  
                disp(' ');
            end
            if 0 & isfield(Chapters(ch_i).Sections(sc_i), 'location_name')
                disp('lokatiefotos:');    
                disp(char(Chapters(ch_i).Sections(sc_i).extratext_names));
                disp('');
            end
        end
    end

    %% Third loop: make and save the placelists
    %initialize the full image list. By the way I sort:
    % - extras, if existing, come first
    % - art comes next, paired with...
    % - ...similar-named location pics
    % - then, the 'decorations' linked to the extras are added
    % - only then, the general decorations, that will act as chapter
    % fillers if nothig else fits
    %-----------------------------------------
    %inititialize:
    NameList=[];     DirList=[];    TypeList=[];
    HasBoxList=[];    ChapterList=[];    RGB_List=[];
    ParagraphList=[];    ParagraphTitleList=[];
    %per chapter:
    [~,L_Chapt]=size(Chapters);
    for ch_i=1:L_Chapt
        L_sections=length(Chapters(ch_i).Sections);
        for sc_i=1:L_sections
            sectionNameList=[];
            sectionDirList=[];
            sectionTypeList=[];
            sectionHasBoxList=[];
            %collect and sort per story 
           %extra figures       
            if isfield(Chapters(ch_i).Sections(sc_i), 'artworks_names')
                sectionNameList=[sectionNameList ; Chapters(ch_i).Sections(sc_i).artworks_names];
                sectionDirList= [sectionDirList;   Chapters(ch_i).Sections(sc_i).artworks_paths];
                sectionTypeList= [sectionTypeList;   Chapters(ch_i).Sections(sc_i).artworks_types];
                sectionHasBoxList=[sectionHasBoxList; Chapters(ch_i).Sections(sc_i).artworks_hasbox];
            end
            if isfield(Chapters(ch_i).Sections(sc_i), 'locations_names')
                sectionNameList=[sectionNameList ; Chapters(ch_i).Sections(sc_i).locations_names];
                sectionDirList= [sectionDirList;   Chapters(ch_i).Sections(sc_i).locations_paths];
                sectionTypeList= [sectionTypeList; Chapters(ch_i).Sections(sc_i).locations_types];
                sectionHasBoxList=[sectionHasBoxList; Chapters(ch_i).Sections(sc_i).locations_hasbox];
            end
            
            %sort the names
            [~,asc_sortidx]=sort(sectionNameList);  %ascending
            sortidx=flipud(asc_sortidx);
            sectionNameList=sectionNameList(sortidx); 
            sectionDirList=sectionDirList(sortidx);
            sectionTypeList=sectionTypeList(sortidx);
            sectionHasBoxList=sectionHasBoxList(sortidx);

            %note: we put the extras in front per section - and their
            %related decorations, if existing, at the end!
            if isfield(Chapters(ch_i).Sections(sc_i), 'extras_names');
                sectionNameList=[Chapters(ch_i).Sections(sc_i).extras_names;
                              sectionNameList];
                sectionDirList= [Chapters(ch_i).Sections(sc_i).extras_paths;
                              sectionDirList];
                sectionTypeList= [Chapters(ch_i).Sections(sc_i).extras_types;
                              sectionTypeList];
                sectionHasBoxList=[Chapters(ch_i).Sections(sc_i).extras_hasbox;
                               sectionHasBoxList];
                if isfield(Chapters(ch_i).Sections(sc_i), 'Xdecorations_names')
                    sectionNameList=[sectionNameList; Chapters(ch_i).Sections(sc_i).Xdecorations_names];
                    sectionDirList= [sectionDirList;  Chapters(ch_i).Sections(sc_i).Xdecorations_paths];
                    sectionTypeList=[sectionTypeList; Chapters(ch_i).Sections(sc_i).Xdecorations_types];
                    sectionHasBoxList=[sectionHasBoxList;Chapters(ch_i).Sections(sc_i).Xdecorations_hasbox];
                end
            end       
            %expand the list with the result of this section
            NameList=[NameList ; sectionNameList]; 
            DirList=[DirList ; sectionDirList];
            TypeList=[TypeList ; sectionTypeList];
            HasBoxList=[HasBoxList; sectionHasBoxList]; 
            
            
            %some final additions such as common chapter-and section numbers:
            LN=length(sectionNameList);
            disp([char(Chapters(ch_i).Sections(sc_i).story_name), '_aantal:' num2str(LN)]);       
            RGB_List=[RGB_List; repmat((Chapters(ch_i).Sections(sc_i).story_color)',LN,1)];
            ChapterList=[ChapterList  ; ch_i+zeros(LN,1)];
            ParagraphList=[ParagraphList  ; sc_i+zeros(LN,1)];
            ParagraphTitleList=[ParagraphTitleList  ; repmat(Chapters(ch_i).Sections(sc_i).story_name, LN,1)];
        end
        %add the collected decorations at the END of the chapter list
        %do this by just repeating the sections loop
        %[UNDER CONSTRUCTION]
        for sc_i=1:L_sections
            %flush the section lists:
            sectionNameList=[];
            sectionDirList=[];
            sectionTypeList=[];
            sectionHasBoxList=[];
            if isfield(Chapters(ch_i).Sections(sc_i), 'decorations_general_names')
                sectionNameList=[sectionNameList; Chapters(ch_i).Sections(sc_i).decorations_general_names];
                sectionDirList= [sectionDirList;  Chapters(ch_i).Sections(sc_i).decorations_general_paths];
                sectionTypeList=[sectionTypeList; Chapters(ch_i).Sections(sc_i).decorations_general_types];
                sectionHasBoxList=[sectionHasBoxList;Chapters(ch_i).Sections(sc_i).decorations_general_hasbox];
            end
            %repeat: expand the list with the result of this section
            NameList=[NameList ; sectionNameList]; 
            DirList=[DirList ; sectionDirList];
            TypeList=[TypeList ; sectionTypeList];
            HasBoxList=[HasBoxList; sectionHasBoxList]; 
                       
            %repeat: some final additions such as common chapter-and section numbers:
            LN=length(sectionNameList);
            disp([char(Chapters(ch_i).Sections(sc_i).story_name), '_aantal:' num2str(LN)]);       
            RGB_List=[RGB_List; repmat((Chapters(ch_i).Sections(sc_i).story_color)',LN,1)];
            ChapterList=[ChapterList  ; ch_i+zeros(LN,1)];
            ParagraphList=[ParagraphList  ; sc_i+zeros(LN,1)];
            ParagraphTitleList=[ParagraphTitleList  ; repmat(Chapters(ch_i).Sections(sc_i).story_name, LN,1)];
            
        end
    end
    %remove multiple use; first placement counts, for now
    if 0
        [NameList,uidx]=unique(NameList,'stable'); 
        DirList=DirList(uidx);
        TypeList=TypeList(uidx);
        HasBoxList=HasBoxList(uidx);
        RGB_List=RGB_List(uidx,:);
        ChapterList=ChapterList(uidx);
        ParagraphList=ParagraphList(uidx);
        ParagraphTitleList=ParagraphTitleList(uidx);
    end
    
    OtherLists.hasboxstory=HasBoxList;
    OtherLists.colors_R=RGB_List(:,1);
    OtherLists.colors_G=RGB_List(:,2);
    OtherLists.colors_B=RGB_List(:,3);
    OtherLists.chapter_numbers=ChapterList;
    OtherLists.paragraph_numbers=ParagraphList;
    OtherLists.paragraph_titles=ParagraphTitleList;
    disp('totaal aantal:'); disp(length(NameList));
    %save
    save([myArtspace.Outdir CatName '.mat'], 'Chapters','NameList', 'DirList', 'TypeList','OtherLists');
    pause(1);
    diary off;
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
    easel_entries.code{ii,1}=thiscode;
    idx=find(strcmp(codelist,thiscode));
    easel_entries.name{ii,1}=allentries(idx,(strcmp(Headers,'naam')));
    easel_entries.path{ii,1}=allentries(idx,(strcmp(Headers,'dir')));
end

function infoX=get_extras_info(ctx,all_extras_entries_txt,all_extras_entries_num, initval)
%depending on the book, works can be linked to different contexts..

%% Specific per work: 
%specific overrides: depending on the book, works can be linked to different contexts.
%this should be specified per work
switch initval.collect.specify_context_per_work
    case 'columns_All'
        context_colname='context_code_all';
        context_use_it_colname='context_use_all';
end

infoX.extras_titles=[];
Headers=all_extras_entries_txt(1,:);
allentries_txt=all_extras_entries_txt(2:end,:);
contextlist=allentries_txt(1:end,find(strcmp(Headers,context_colname)));
contextuselist=allentries_txt(1:end,find(strcmp(Headers,context_use_it_colname)));
ctx_idx=find(strcmp(contextlist,ctx));
if ~isempty(ctx_idx)
    infoX.extras_titles=allentries_txt(ctx_idx,find(strcmp(Headers,'name')));
    infoX.extras_filenames=allentries_txt(ctx_idx,find(strcmp(Headers,'filename')));
    infoX.sourcepathnames=allentries_txt(ctx_idx,find(strcmp(Headers,'sourcepath')));
    infoX.sourceprojectnames=allentries_txt(ctx_idx,find(strcmp(Headers,'sourceproject')));
    infoX.lanes=all_extras_entries_num(ctx_idx,find(strcmp(Headers,'lanes'))-5);
end

function box_info=get_this_box_info(box_name,all_box_entries,myArtspace)
%get info related to box story
DB_txt_pth=myArtspace.DB_txt_pth;
Headers=all_box_entries(1,:);
allentries=all_box_entries(2:end,:);
c1=find(strcmp(Headers,'code'));
namelist=allentries(1:end,find(strcmp(Headers,'naam')));
box_info.name=box_name;
idx=find(strcmp(namelist,box_name));
box_info.filename=[box_name(1:end-4) '.txt'];
box_info.pathname=DB_txt_pth;
box_info.titel=allentries(idx,(strcmp(Headers,'titel')));

function [all_box_info, names2use]=get_all_box_info(all_box_entries_num,all_box_entries_txt,initval)
%note box limit:
box_acceptance=initval.artdesign.box_acceptance;
Headers=all_box_entries_txt(1,:);
all_box_entries_txt=all_box_entries_txt(2:end,:);

col_use_it_all=find(strcmp(Headers,'use_it'))-2;
use_it_all=all_box_entries_num(:,col_use_it_all);

col_ranking_all=find(strcmp(Headers,'ranking'))-2;
ranking_all=all_box_entries_num(:,col_ranking_all);
sel=find(use_it_all==1 & ranking_all>=box_acceptance);



col_nms=find(strcmp(Headers,'naam'));
all_box_info.names=(all_box_entries_txt(sel,col_nms));

col_type=find(strcmp(Headers,'type'));
all_box_info.types=(all_box_entries_txt(sel,col_type));

col_use_it=find(strcmp(Headers,'use_it'))-2;
all_box_info.use_it=all_box_entries_num(sel,col_use_it);

col_ranking=find(strcmp(Headers,'ranking'))-2;
all_box_info.ranking=all_box_entries_num(sel,col_ranking);

names2use=all_box_info.names;

function story_entries=get_story_info(story_code,all_story_entries_txt,allentries_num,myArtspace)
%get story information
DB_stories_txt_pth=myArtspace.DB_stories_txt_pth;
Headers=all_story_entries_txt(1,:);
allentries_txt=all_story_entries_txt(2:end,:);
c1=find(strcmp(Headers,'code'));
codelist=allentries_txt(1:end,find(strcmp(Headers,'code')));
story_entries.code=story_code;
idx=find(strcmp(codelist,story_code));
story_entries.code=allentries_txt(idx,(strcmp(Headers,'code')));
story_entries.file=allentries_txt(idx,(strcmp(Headers,'filenaam')));
story_entries.prepath=allentries_txt(idx,(strcmp(Headers,'prepath')));
story_entries.titel=allentries_txt(idx,(strcmp(Headers,'titel')));
story_entries.color=[allentries_num(idx,(strcmp(Headers,'RGB_r')));
                   allentries_num(idx,(strcmp(Headers,'RGB_g')));
                   allentries_num(idx,(strcmp(Headers,'RGB_b')))];
%the 'ctx' files are with specific projects, if applicable              
if isfile([DB_stories_txt_pth, char(story_entries.file)])
    story_entries.prepath='JK_Art_recent\';
    story_entries.project='Continuous\matlab_art\2021_PageBuilder\Book_texts\text_ctx_all\';
else
    story_entries.prepath=allentries_txt(idx,(strcmp(Headers,'prepath')));
    story_entries.project=allentries_txt(idx,(strcmp(Headers,'project')));    
end              
               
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



function [timeslot,artwork_lines]=make_art_lines(namelist);
artwork_lines=[];
timeslot=[];

LN=length(namelist);
if LN>0
firstwork=char(namelist{1}); 
firstdate=firstwork(1:10);
lastwork=char(namelist{LN});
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
    switch typo
        case 'block',artwork_lines{ii}=artname_short;
        case 'line', 
            if 0
                thisartname=['[' num2str(ii),'] ', artname_short, '(' ,artname_date , '), '];
                artwork_lines=[artwork_lines ,thisartname];
            else
                thisartname=['[' num2str(ii), '] ; '];
                artwork_lines=[artwork_lines ,thisartname];
            end
    end
end
end

function story_artidx=get_artwork(BookName,entries,ctx,initval);
%Seelction criteria for finding art!
LE=length(entries.Context);
matches=zeros(LE,1);
for ii=1:LE
    ctxi=char(entries.Context{ii});
    rnki=entries.Ranking(ii);    
    this_section=contains(ctxi,ctx);
    use_expo=entries.Expo(ii);
    sold=strcmp(entries.Sold(ii),'y');
    mainother=char(entries.Type{ii});
    isbook=contains(BookName,'Book');
    if isbook
            ranklimit=initval.artdesign.ranklimit;  %quality limit, note that use-it overrules that          
            good_Q_or_sold=(rnki>=ranklimit)| sold;
            %matches(ii)=((this_section && good_Q_or_sold) && no_veto==1);
            matches(ii)=((this_section && good_Q_or_sold));
    end
    isexpo=contains(BookName,'Expositie');
    if isexpo
        matches(ii)=(this_section && use_expo);
    end
end
story_artidx=find(matches==1);
dum=1;


function [Chapters, init_chapter]=build_book_from_excel(all_entries_num,all_entries_txt);
Headers=all_entries_txt(1,:);
all_entries_txt=all_entries_txt(2:end,:);

chapter_no=all_entries_num(:,(strcmp(Headers,'hfst')));
sectie_no=all_entries_num(:,(strcmp(Headers,'sectie')));
code=all_entries_txt(:,(strcmp(Headers,'code')));
chaps=all_entries_txt(:,(strcmp(Headers,'hoofdstuk')));

[ch_n,idx]=unique(chapter_no(~isnan(chapter_no)));
chapternames=chaps(idx);
for ii=1:length(ch_n);
    Chapters(ii).Name=chapternames(ii);
    sel_sectie=find(chapter_no==ch_n(ii));
    init_chapter(ii).sectionlist=code(sel_sectie);
    disp(Chapters(ii).Name);
    disp(init_chapter(ii).sectionlist);
end
dum=1;

                      
  
          
