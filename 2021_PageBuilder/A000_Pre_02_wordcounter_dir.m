function A000_Pre_02_wordcounter_dir
%-------------------------------------------------------------------
%Title(replace)
%
%Summary: count words
%

%-------------------------------------------------------------------
%paste directories and your search string (no *wildcards*)
progdir=pwd;
%defaults
txt_template=['*.txt'];
do_singlefile=0;
projectdirlist={''};
do_singledir=0;  %one directory, no subdirectories
switch 4
    case 1  %raw available stories, NO artlists or chapter titles  
        mainprojectdir=swap_path('\Dropbox\JK_Art_recent\Continuous\matlab_art\2021_PageBuilder\Book_texts\');
        projectdirlist={'text_ctx_section',...
                        'text_box_art',...
                     'text_box_extras'}; 
   case 2 %single file analysis: current max all stories 
        do_singledir=1;  %one directory, no subdirectories
        do_singlefile=1;
        mainprojectdir=swap_path('Dropbox\JK_Art_recent\Continuous\matlab_art_output\2021_Verhalen\');
        txt_template=['Book_Klad_January 15 2022 12_30_46_PM.txt'];
   case 3 %single file analysis: close to V0.0.3
        do_singledir=1;  %one directory, no subdirectories
        do_singlefile=1;
        mainprojectdir=swap_path('Dropbox\JK_Art_recent\Continuous\matlab_art_output\2021_Verhalen\');
        txt_template=['Book_All_January 04 2022  4_00_00_PM.txt'];  
   case 4 %single file analysis: prpeare V0.0.4
        do_singledir=1;  %one directory, no subdirectories
        do_singlefile=1;
        mainprojectdir=swap_path('Dropbox\JK_Art_recent\Continuous\matlab_art_output\2021_Verhalen\');
        txt_template=['Book_All_January 16 2022  8_59_18_PM.txt'];
end
clc
    disp('Text Ovezicht');
    disp('Jacob Kerssemakers')
    disp(date);
    dt = datestr(now, 'mmmm_dd_yyyy_HH_MM');
    nm=strcat('Tekst_teller'); 
    cd(mainprojectdir);
    diary(strcat(nm,'.txt')); 
    cd(progdir);
    totaltextfile=0;
    totalcharcount=0;
    totalcharcount_nospaces=0;
    totalwordcount=0;
    totalsentencecount=0;
 
for pr=1:length(projectdirlist)
    textfiles=0;
    charcount=0;
    charcount_nospaces=0;
    wordcount=0;
    sentencecount=0;
    projectname=projectdirlist{pr};
    matlabsubpaths={''};   
    singledir=[mainprojectdir, projectname, '\'];     
    Nsubdirs=length(matlabsubpaths);

    if do_singledir, lp=1;end
        disp(' ');       
        foundmatches=0;   
            for ii=1:Nsubdirs %for all subdirpaths
                subdir=matlabsubpaths(ii);
                p = genpath(char(strcat(singledir,subdir))); 
                %String containing all (sub)dirs
                lp=length(p);
                cnt=0;
                oldi=1; nwi=oldi;
                while cnt<lp                        %separate out directory names
                    cnt=cnt+1;
                    nwi=nwi+1;
                    str=char(p(cnt));
                    if strcmp(str,';')              %This is one directory name
                        dirnm=p(oldi:nwi-2);
                        if do_singledir, 
                        dirnm=singledir;
                        cnt=lp;
                        end
                        dirnm;
                        cd(dirnm);                       %read the m.file names in this directory
                        FilNames=dir(txt_template);
                        lm=length(FilNames);
                        for j=1:lm  %for all matlab files found
                            nm=FilNames(j).name;
                            xx=strfind(nm, '._');
                            if length(xx)<1
                                filecontent=textread(nm, '%s', 'delimiter', '\n','whitespace', '', 'bufsize',50000);                   
                                txtfilestruct=Evaluate_txt_File(filecontent);     
                                textfiles=textfiles+1;
                                charcount=charcount+txtfilestruct.charactercount;
                                charcount_nospaces=charcount_nospaces+txtfilestruct.charactercount_nospaces;
                                        wordcount=wordcount+txtfilestruct.wordcount;
                                sentencecount=sentencecount+txtfilestruct.sentencecount;                       
                            end
                        end
                        oldi=nwi;
                        cd(progdir);
                    end     
                end
                totaltextfile=totaltextfile+textfiles;
                totalcharcount=totalcharcount+charcount;
                totalcharcount_nospaces=totalcharcount_nospaces+charcount_nospaces;
                totalwordcount=totalwordcount+wordcount;
                totalsentencecount=totalsentencecount+sentencecount;   
                
            end

    
    disp(' ');
    disp(strcat('text code associated with project:',singledir));
    disp(strcat('number of characters:',num2str(charcount)));
    disp(strcat('number of characters, no spaces:',num2str(charcount_nospaces)));
    disp(strcat('number of words:',num2str(wordcount)));
    disp(strcat('number of sentences:',num2str(sentencecount)));
    disp(strcat('number of files:',num2str(textfiles)));
    disp('__________________________________________________________');
    
end
 disp(' ');
    disp('Totals');
    disp(strcat('number of characters:',num2str(totalcharcount)));
    disp(strcat('number of characters_nospaces:',num2str(totalcharcount_nospaces)));
    disp(strcat('number of words:',num2str(totalwordcount)));
    disp(strcat('number of sentences:',num2str(totalsentencecount)));
    disp(strcat('number of files:',num2str(totaltextfile)));
    disp(strcat('pages estimate:',num2str(round(totalwordcount/500))));
    disp(strcat('wordlength estimate:',num2str(round(totalcharcount/totalwordcount))));
    disp('__________________________________________________________');
diary off

function txt_filestruct=Evaluate_txt_File(content)
%This function evaluates a piece of matlab code 'content' for
%matlab functions, comments etc. It is intended to allow the user to see if
%functions are of interest to store separately.      
    lc=length(content);
    txt_filestruct.paragraphlength=lc;
    txt_filestruct.sentencecount=0;
    txt_filestruct.charactercount=0;
    txt_filestruct.charactercount_nospaces=0;
    txt_filestruct.wordcount=0; 
    
    for k=1:lc  %read in all lines
        lne=(char(content(k)));  %this is the current line 
        N_space=length(strfind(lne,' '));
        txt_filestruct.charactercount=txt_filestruct.charactercount+length(lne);
        txt_filestruct.charactercount_nospaces=txt_filestruct.charactercount_nospaces+length(lne)-N_space; 
        txt_filestruct.sentencecount=txt_filestruct.sentencecount+...
                                        length(strfind(lne,'.'));
                                           
        N_triplespace=round(length(strfind(lne,'   '))/3);  %find space blocks
        N_singlespace=N_space-3*N_triplespace;
        txt_filestruct.wordcount=txt_filestruct.wordcount+N_singlespace; 
    end     
     
