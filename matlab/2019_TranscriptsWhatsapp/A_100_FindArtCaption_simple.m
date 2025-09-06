function captions=A_100_FindArtCaption_simple(projectpath,do_singledir);
%JWJK_A:-------------------------------------------------------------------
%outputs a list of filenames, to be used as a link to the art pictures
%the data provides a full adress to find the text that belongs to the
%artwork.
%The text was dictated to Whatsapp and therefore includes the need for some extra interpretation
%This is not any different from what we do when watching paintings.
%Jacob Kers, 2018

%Find captions in text files:
% caption.whatsappfilename: list of filenames the caption was found
% caption.filename: list of the jpg name of the file
% caption.line: list of text lines of the caption
% caption.start: list of start indices of the caption
% captions.stats_words
% captions.stats_sentences
%%JWJK_A:-------------------------------------------------------------------

clc
clear all
if nargin <2
%header file
do_singledir=1;  %Use this if you want to search one directory, no subdirectories
%paste directories and your search string (no *wildcards*)
projectpath=[pwd ,'\'];
textfilesubpaths={''};   

switch 1
    case 1, singledir=projectpath;
end
end


%% organize caption DB
TextKeymarkers=[{'jacobkerssemakers:'}]; %to recognize specific paragraphs etc 
FileKeymarkers=[{'Works'}]; %to recognize specific paragraphs etc 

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
    for ii=1:Nsubdirs %for all subdirpaths
        p = genpath(char(strcat(projectpath,textfilesubpaths(ii)))); 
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
                cd(dirnm);    %read the m.file names in this directory
                FilNames=dir(strcat('WhatsApp*', filekey,'*.txt'));
                lm=length(FilNames);
                for j=1:lm  %for all matlab files found
                    nm=FilNames(j).name;
                    xx=strfind(nm, '._');
                    if length(xx)<1
                        filecontent=textread(nm, '%s', 'delimiter', '\n','whitespace', '');                   
                        Whatsapp=Evaluate_caption_file(filecontent,HeaderLabel);
                        totalcaptioncount=totalcaptioncount+Whatsapp.count;
                        totalcharcount=totalcharcount+sum(Whatsapp.charactercount);
                        totalwordcount=totalwordcount+sum(Whatsapp.wordcount);
                        totalsentencecount=totalsentencecount+sum(Whatsapp.sentencecount);
         
                        for wi=1:Whatsapp.count
                            caption.whatsappdirname=[caption.whatsappdirname ; {dirnm}]; %list of filenames the caption was found
                            caption.whatsappfilename=[caption.whatsappfilename ; {nm}]; %list of filenames the caption was found
                        end
                        caption.lineindex=[caption.lineindex ; Whatsapp.lineindex']; %list of text lines of the caption
                        caption.startindex=[caption.startindex ; Whatsapp.startindex']; %list of text lines of the caption
                        caption.stats_words=[caption.stats_words ; Whatsapp.wordcount']; %list of text lines of the caption
                        caption.stats_sentences=[caption.stats_sentences ; Whatsapp.sentencecount']; %list of text lines of the caption
                        caption.artfiles=[caption.artfiles; (Whatsapp.artfiles)'];
                    end
                end
                oldi=nwi;
                cd(progdir);
            end     
        end
    end
end


%% fetch captions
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

% disp(strcat('file text associated with project:',projectpath));
% disp(' ');
% disp(caption.artfiles);
for bb=1:3,disp(' ');end
disp(strcat('number of captions:',num2str(totalcaptioncount)));
disp(strcat('number of characters:',num2str(totalcharcount)));
disp(strcat('number of words:',num2str(totalwordcount)));
disp(strcat('number of sentences:',num2str(totalsentencecount)));

function Fetch_caption(artfilename,caption);
idxes=find(strcmp(artfilename,(caption.artfiles))==1);   
if ~isempty(idxes)
    disp(artfilename);        
    for jj=1:length(idxes)  %all text found
        filepth=strcat(char(caption.whatsappdirname{idxes(jj)}),'\',char(caption.whatsappfilename{idxes(jj)}));
        filecontent=textread(filepth, '%s', 'delimiter', '\n','whitespace', '');
        captiontextline=char(filecontent(caption.lineindex(idxes(jj))));
        captiontext=captiontextline(caption.startindex(idxes(jj)):end);
        
        disp(captiontext);
    end
        disp('------------------------------');
        %disp('_________________________________________________');
        dum=1;
else
    disp('not found')
end
dum=1;

function caption=Evaluate_caption_file(content,HeaderLabel)
%This function evaluates a piece of whatsapp text for
%work entries. 

%rewrite: export: 
%art entry; %description 
%stats per entry: character count, global word count, sentence count(?)
%possibly add 'search for keywords' list here!
%''injectiespuiten' 'kano', 'palet' etc
%
    lc=length(content);
   
    caption.count=0;
    caption.lineindex=[];        %number of taglines found
    caption.startindex=[];        %number of taglines found
    caption.charactercount=[];
    caption.wordcount=[];
    caption.sentencecount=[];
    caption.artfiles={[]};
    cnt=0;
    for kk=1:lc  %read in all lines to find line indices of captions
        lne=(char(content(kk)));  %this is the current line         
        %various text to recognize comments    
       
        foundcaption=strfind(lne,HeaderLabel);
       
        if length(foundcaption)>0 %found a caption!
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
            %indices of lines          
            caption.charactercount(cnt)=length(line1);
            caption.wordcount(cnt)=length(words);
            caption.sentencecount(cnt)=length(periods)-1; 
        end  
    end
    dum=1;
   
