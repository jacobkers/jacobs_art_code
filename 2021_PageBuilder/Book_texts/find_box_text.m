function captions=find_box_text
%JWJK_A:-------------------------------------------------------------------
%Read a text file to find descriptions of jpg art
%Jacob Kers, 2018

%Find captions in text files:
% caption.whatsappfilename: list of filenames the caption was found
% caption.filename: list of the jpg name of the file
% caption.line: list of text lines of the caption
% caption.start: list of start indices of the caption
% captions.stats_words
% captions.stats_sentences


clc
clear all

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

foundmatches=0;

nm='pre_box_texten.txt';
filecontent=textread(nm, '%s', 'delimiter', '\n','whitespace', '');                   
Boxes=Evaluate_caption_file(filecontent,'.jpg');
totalcaptioncount=totalcaptioncount+Boxes.count;
totalcharcount=totalcharcount+sum(Boxes.charactercount);
totalwordcount=totalwordcount+sum(Boxes.wordcount);
totalsentencecount=totalsentencecount+sum(Boxes.sentencecount);

for wi=1:Boxes.count
caption.whatsappdirname=[caption.whatsappdirname ; {dirnm}]; %list of filenames the caption was found
caption.whatsappfilename=[caption.whatsappfilename ; {nm}]; %list of filenames the caption was found
end
caption.lineindex=[caption.lineindex ; Boxes.lineindex']; %list of text lines of the caption
caption.startindex=[caption.startindex ; Boxes.startindex']; %list of text lines of the caption
caption.stats_words=[caption.stats_words ; Boxes.wordcount']; %list of text lines of the caption
caption.stats_sentences=[caption.stats_sentences ; Boxes.sentencecount']; %list of text lines of the caption
caption.artfiles=[caption.artfiles; (Boxes.artfiles)'];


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
%This function evaluates a piece of text for
%work entries. 

    lc=length(content);  
    cnt=0;
    for kk=1:lc  %read in all lines to find line indices of captions
        lne=(char(content(kk)));  %this is the current line
        lne_nxt=(char(content(kk+1)));
        %various text to recognize comments         
        foundcaption=strfind(lne,HeaderLabel);       
        if length(foundcaption)>0 %found a caption!
            cnt=cnt+1;
            caption.count=cnt; 
            caption.lineindex(cnt)=kk;
            artname=lne(1:foundcaption-1);
            line1=lne_nxt(1:end);
            words_idx=(strfind(line1,blanks(1)));
            caption.isokay=isempty(strfind(line1,'XXX'));  
            caption.box_text=line1;
            %indices of lines          
            caption.charactercount(cnt)=length(line1);
            caption.wordcount(cnt)=length(words_idx);
            dum=1;
        end  
    end
    
   
