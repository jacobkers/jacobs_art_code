README_details_Jacob_Art__March_22_2023_11_21
__________________________________________________________
This text lists all annotated comment sections in the code from this directory.   
Order of listing:
* main: project-specific shell programs
* secondary: project-specific sub-programs
* tools: small general-use sub-functions
* favorite tools
_________________________________________________________
       
 
# Function list
 
________________
## Main analysis:
 
* A_100_FindArtCaption_simple
* Cat100_GetSelectedCatalogue
* DB0251_Enhance_Resave_WorkSelection
* DB025_Rankworks
* DB030_ReadWriteDataBase_AddCols
* DB032_readwrite_dataBase_add_clicked_names
* DB033_NameCorrector
* Wielmaker
 
________________
## Sub analysis:
 
 
________________
## Tools:
 
* Get_ClickRanking
* Get_ClickList
* P_Color
* GetCanvasImage
* prf_outlier_flag
 
________________
## Favorite tools:
 
* Jacobs_Matlab_ManualMaker_art
 
# Full description
 
________________
## Main analysis:
 
 
it also outputs a list of filenames, to be used as a link to the art pictures
the data provides a full adress to find the text that belongs to the
artwork.
The text was dictated to Whatsapp and therefore includes the need for some extra interpretation
This is not any different from what we do when watching paintings.
Jacob Kers, 2018
Find captions in text files:
 caption.whatsappfilename: list of filenames the caption was found
 caption.filename: list of the jpg name of the file
 caption.line: list of text lines of the caption
 caption.start: list of start indices of the caption
 captions.stats_words
 captions.stats_sentences
clc
clear all
if nargin <2
header file
do_singledir=1;  Use this if you want to search one directory, no subdirectories
paste directories and your search string (no *wildcards*)
projectpath=[pwd ,'\'];
textfilesubpaths={''};   
switch 1
    case 1, singledir=projectpath;
end
end
 organize caption DB
TextKeymarkers=[{'jacobkerssemakers:'}]; to recognize specific paragraphs etc 
FileKeymarkers=[{'Works'}]; to recognize specific paragraphs etc 
NHeaders=length(TextKeymarkers);
totalcaptioncount=0;
totalcharcount=0;
totalwordcount=0;
totalsentencecount=0;
caption.artfiles=[];
caption.whatsappdirname=[];
caption.whatsappfilename=[];
caption.lineindex=[];
caption.startindex=[];
caption.stats_words=[];
caption.stats_sentences=[];
progdir=pwd;
Nsubdirs=length(textfilesubpaths);
foundmatches=0;
if do_singledir, lp=1;end
filekey=char(FileKeymarkers(1));
for hh=1:NHeaders
    HeaderLabel=char(TextKeymarkers(hh));       
    for ii=1:Nsubdirs for all subdirpaths
        p = genpath(char(strcat(projectpath,textfilesubpaths(ii)))); 
        String containing all (sub)dirs
        lp=length(p);
        cnt=0;
        oldi=1; nwi=oldi;
        while cnt<lp                        separate out directory names
            cnt=cnt+1;
            nwi=nwi+1;
            str=char(p(cnt));
            if strcmp(str,';')              This is one directory name
                dirnm=p(oldi:nwi-2);
                if do_singledir, 
                    dirnm=singledir;
                    cnt=lp;
                end
                dirnm;
                cd(dirnm);    read the m.file names in this directory
                FilNames=dir(strcat('WhatsApp*', filekey,'*.txt'));
                lm=length(FilNames);
                for j=1:lm  for all matlab files found
                    nm=FilNames(j).name;
                    xx=strfind(nm, '._');
                    if length(xx)<1
                        filecontent=textread(nm, 's', 'delimiter', '\n','whitespace', '');                   
                        Whatsapp=Evaluate_caption_file(filecontent,HeaderLabel);
                        totalcaptioncount=totalcaptioncount+Whatsapp.count;
                        totalcharcount=totalcharcount+sum(Whatsapp.charactercount);
                        totalwordcount=totalwordcount+sum(Whatsapp.wordcount);
                        totalsentencecount=totalsentencecount+sum(Whatsapp.sentencecount);
         
                        for wi=1:Whatsapp.count
                            caption.whatsappdirname=[caption.whatsappdirname ; {dirnm}]; list of filenames the caption was found
                            caption.whatsappfilename=[caption.whatsappfilename ; {nm}]; list of filenames the caption was found
                        end
                        caption.lineindex=[caption.lineindex ; Whatsapp.lineindex']; list of text lines of the caption
                        caption.startindex=[caption.startindex ; Whatsapp.startindex']; list of text lines of the caption
                        caption.stats_words=[caption.stats_words ; Whatsapp.wordcount']; list of text lines of the caption
                        caption.stats_sentences=[caption.stats_sentences ; Whatsapp.sentencecount']; list of text lines of the caption
                        caption.artfiles=[caption.artfiles; (Whatsapp.artfiles)'];
                    end
                end
                oldi=nwi;
                cd(progdir);
            end     
        end
    end
end
 fetch captions
disp('Captions');
disp('Jacob Kerssemakers')
disp(date);
disp(' ');
if 0
    FF=length(caption.artfiles);
    for ii=1:FF
        artfilename=caption.artfiles{ii};
        Fetch_caption(artfilename,caption);
    end
else
    artfilename='2018_09_01 Duinlover';
    Fetch_caption(artfilename,caption);
end
 disp(strcat('file text associated with project:',projectpath));
 disp(' ');
 disp(caption.artfiles);
for bb=1:3,disp(' ');end
disp(strcat('number of captions:',num2str(totalcaptioncount)));
disp(strcat('number of characters:',num2str(totalcharcount)));
disp(strcat('number of words:',num2str(totalwordcount)));
disp(strcat('number of sentences:',num2str(totalsentencecount)));
function Fetch_caption(artfilename,caption);
idxes=find(strcmp(artfilename,(caption.artfiles))==1);   
if ~isempty(idxes)
    disp(artfilename);        
    for jj=1:length(idxes)  all text found
        filepth=strcat(char(caption.whatsappdirname{idxes(jj)}),'\',char(caption.whatsappfilename{idxes(jj)}));
        filecontent=textread(filepth, 's', 'delimiter', '\n','whitespace', '');
        captiontextline=char(filecontent(caption.lineindex(idxes(jj))));
        captiontext=captiontextline(caption.startindex(idxes(jj)):end);
        
        disp(captiontext);
    end
        disp('------------------------------');
        disp('_________________________________________________');
        dum=1;
else
    disp('not found')
end
dum=1;
function caption=Evaluate_caption_file(content,HeaderLabel)
This function evaluates a piece of whatsapp text for
work entries. 
rewrite: export: 
art entry; description 
stats per entry: character count, global word count, sentence count(?)
possibly add 'search for keywords' list here!
''injectiespuiten' 'kano', 'palet' etc
    lc=length(content);
   
    caption.count=0;
    caption.lineindex=[];        number of taglines found
    caption.startindex=[];        number of taglines found
    caption.charactercount=[];
    caption.wordcount=[];
    caption.sentencecount=[];
    caption.artfiles={[]};
    cnt=0;
    for kk=1:lc  read in all lines to find line indices of captions
        lne=(char(content(kk)));  this is the current line         
        various text to recognize comments    
       
        foundcaption=strfind(lne,HeaderLabel);
       
        if length(foundcaption)>0 found a caption!
            cnt=cnt+1;
            caption.count=cnt; 
            caption.lineindex(cnt)=kk;
            
            artnamestart=foundcaption+length(HeaderLabel)+1;
            line1=lne(artnamestart:end);
            periods=strfind(line1,'.');
            words=strfind(line1,blanks(1));
            if ~isempty(periods)
                if periods(1)>50,periods(1)=50;end
                artnamestop=periods(1)+artnamestart-2;
            else
                artnamestop=5+artnamestart-2;
            end
            caption.startindex(cnt)=artnamestop+3;
            caption.artfiles{cnt}=lne(artnamestart:artnamestop);
            indices of lines          
            caption.charactercount(cnt)=length(line1);
            caption.wordcount(cnt)=length(words);
            caption.sentencecount(cnt)=length(periods)-1; 
        end  
    end
    dum=1;
 
Name: A_100_FindArtCaption_simple
 
Parameters in: projectpath,do_singledir
 
Parameters out:  captions
 
code reference:A_100_FindArtCaption_simple line:2
__________________________________________________________ 
 
 
keyword-selection of  works
Summary: his function reads my full art database; loads an image from one year; finds the
corresponding row;  write  results to
command line
Input: images, excel database
Output: command line: index&ranking, to be pasted to buffer excel
References: Jacob Kers 2017 
 
Name: Cat100_GetSelectedCatalogue
 
Parameters in: initval
 
Parameters out: Headers,catnumbers_out,catstrings_out,row_candidates,entries
 
code reference:Cat100_GetSelectedCatalogue line:2
__________________________________________________________ 
 
 
keyword-selection of  works
Summary: his function reads my full art database; loads an image from one year; finds the
corresponding row;  write  results to
command line
Input: images, excel database
Output: command line: index&ranking, to be pasted to buffer excel
References: Jacob Kers 2017 
 
Name: DB0251_Enhance_Resave_WorkSelection
 
Parameters in: no input
 
Parameters out: no output
 
code reference:DB0251_Enhance_Resave_WorkSelection line:2
__________________________________________________________ 
 
 
Click-ranking of works
Summary: his function reads my full art database; loads an image from one year; finds the
corresponding row; perform a ranking action; write ranking results to
command line
Approach: rank by cursor: leftmost in picture=0 (bad); right most  is 100
(good)
Input: images, excel database
Output: command line: index&ranking, to be pasted to buffer excel
References: Jacob Kers 2017 
 
Name: DB025_Rankworks
 
Parameters in: no input
 
Parameters out: no output
 
code reference:DB025_Rankworks line:2
__________________________________________________________ 
 
 
Click-ranking of database-categorized works
Summary: his function reads my full art database and writes is as a dated
copy with possibly some column additions or changes
Input: images, excel database
Output: command line: index&ranking, to be pasted to buffer excel
References: Jacob Kers 2017 
 
Name: DB030_ReadWriteDataBase_AddCols
 
Parameters in: no input
 
Parameters out: no output
 
code reference:DB030_ReadWriteDataBase_AddCols line:2
__________________________________________________________ 
 
 
Click-ranking of database-categorized works
Summary: his function reads my full art database and writes is as a dated
copy with possibly some column additions or changes
Input: images, excel database
Output: command line: index&ranking, to be pasted to buffer excel
References: Jacob Kers 2017 
 
Name: DB032_readwrite_dataBase_add_clicked_names
 
Parameters in: no input
 
Parameters out: no output
 
code reference:DB032_readwrite_dataBase_add_clicked_names line:2
__________________________________________________________ 
 
 
batch rename works
1) copy the full DB.xlsx, add a column NEW NAME and change fields at wish
2) copy the art directory as safety buffer; check consistency
3  perform renameing
4 check DB and Dir consistency with new column
5 if all okay, rename
Summary: his function reads my full art database and writes is as a dated
copy with possibly some column additions or changes
Input: images, excel database
Output: command line: index&ranking, to be pasted to buffer excel
References: Jacob Kers 2017 
 
Name: DB033_NameCorrector
 
Parameters in: no input
 
Parameters out: no output
 
code reference:DB033_NameCorrector line:2
__________________________________________________________ 
 
 
 ### Wielmaker
 description: functie om cirkel-lijst uit te rekenen
    
 approach: gewoon geometrie plus wat rek-eigenschappen.    
 references: Jacob Kerssemakers, 2022
 
Name: Wielmaker
 
Parameters in: no input
 
Parameters out: no output
 
code reference:Wielmaker line:2
__________________________________________________________ 
 
 
________________
## Sub analysis:
 
 
________________
## Tools:
 
 
read a click-ranked table of file index and rank; build a column from
these. empty elements are left at 0
Note that re-ranking overrrules earlier occurences of same entry
 
Name: Get_ClickRanking
 
Parameters in: InPath,ValuesIN_num
 
Parameters out: RankingCol,Fit2ShowCol,MisCatCol
 
code reference:DB030_ReadWriteDataBase_AddCols line:145
__________________________________________________________ 
 
 
read a clicked namelist ; build a column from
these. empty elements are left at 0
Note that re-ranking overrrules earlier occurences of same entry
 
Name: Get_ClickList
 
Parameters in: bookpath,FileNames
 
Parameters out:  click_col
 
code reference:DB032_readwrite_dataBase_add_clicked_names line:87
__________________________________________________________ 
 
 
Title: crosshair clicking workaround
Summary: This function presents a workaround for the extremely annoying matlab bug:
fail to refresh corsor crosshairs in 'pcolor' plots
Approach: tranform matrix to image and use image commands. Note: click
coordinates are in amge pixels, use input width and height to back-correct. 
Input:matrix,show width,show height, colormap
Output: none
References: JWJK 2012 or so
 
Name: P_Color
 
Parameters in: matrix,wo,ho, colmap
 
Parameters out:  dum
 
code reference:P_Color line:2
__________________________________________________________ 
 
 
    Title: Get a background illumination image.
    Summary: 
    Background Correction: take the medians of 
    sub_regions or 'tiles' and  smooth the result. The resulting image is
    taken as representative for an uneven illumination background
    Input: image, number of tiles per image width
    Output: background image, same size as original
    Reference: Cees Dekker Lab, Project: MinED; researcher Grzegorz Pawlik; 
    code designed & written Jacob Kerssemakers 2016 
 
Name: GetCanvasImage
 
Parameters in: im,radius
 
Parameters out:  im_back
 
code reference:GetCanvasImage line:2
__________________________________________________________ 
 
 
    this function is meant to find a representative value for a standard
    deviation in a heavily skewed distribution (typically, flat prf with
     peaks). It calculates the standard deviation and average the prf;
     Based on these, outliers are determined and excluded for a new calculation
     of average and SD; this is repeated until sigma does not change anymore too much
     This is repeated until the new sigma does not change much anymore
    output: positions of outliers. Jacob Kers 2013 and before
    input (suggested):
         data: single data array
         tolerance: beyond how many sigmas is considered outlier (3)
         sigchange: stop iteration if relative decrease of sigma is less (0.7)
         how: consider positive outliers, or all ('all' /'positive'
         sho: (for demo only) show intermediate graphs (0)
    output: 
        flags: positions of outliers
        cleandata: data w/o outliers
      Reference: Cees Dekker Lab, 
      code designed & written Jacob Kerssemakers 2016 
 
Name: prf_outlier_flag
 
Parameters in: prf,tolerance,sigchange,how,sho
 
Parameters out: flag,cleanprf
 
code reference:prf_outlier_flag line:2
__________________________________________________________ 
 
 
________________
## Favorite tools:
 
 
Summary: Auto-generate file comments
Description
This tool is intended to build an auto-updating quicksheet for use of custom code packages 
 The program searches all m.files in a project directory for any
piece of text betwen two taglines 
These lines are used to indicate function descriptions or important sections 
 for example to find back places where data is saved. 
 Format (start and stop lines should be strict; spaces are functional in
Markdown to separate paragraphs. parameters are automatically fetched
J[]----[add JWJK_:ABCorC*]----------------------------------------------------
 ### Title, to replace
 description: this should be a concise summary of what the function aims to do
    
 approach: this should be a more step-by-step technical description.    
* step 1
* step 2
     
 references: Jacob Kerssemakers, Cees Dekker Lab, Delft (2020--)
:J[]-----[add JWJK_:ABCorC*]------------------------------------------------
 sections are sorted as follows:
  A: main programs: project-specific shell programs
  B: secondary programs are project-specific sub-programs 
  C: tools are small sub-functions')
  C* favorite tools" are handy sub-functions of common interest
Input: pre-set choice of project directories, below in 'Work_project'
since the person of the reasearcher is the most stable factor, I use this
as label. option: do_singledir=0: all subdirectory content is added,
otherwise not.
Output: data-stamped text files in the respective directories. 
When copied&pasted in a github readme.md, it reads in a convenient format
References: written by Jacob Kerssemakers, 2014. Last update nov 2020 
 
Name: Jacobs_Matlab_ManualMaker_art
 
Parameters in: no input
 
Parameters out: no output
 
code reference:Jacobs_Matlab_ManualMaker_art line:2
__________________________________________________________ 
 
 
# Summary
Matlab code associated with project:C:\Users\jkerssemakers\Dropbox\JK_Art_recent\Continuous\matlab_art\\
 
Generated by Jacobs_Matlab_ManualMaker; date:March_22_2023_11_21
 
Run from local dir: C:\Users\jkerssemakers\Dropbox\JK_Art_recent\Continuous\matlab_art\tools
* number of searched characters:2120092
* number of searched code lines:63084
* number of searched functions:1464
* number of included descriptions:14
 
__________________________________________________________
