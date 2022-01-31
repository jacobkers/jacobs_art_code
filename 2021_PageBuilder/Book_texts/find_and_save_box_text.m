function captions=find_and_save_box_text
%Read a large text file (asted from word) to find descriptions of jpg art
%allows easy editing in word
%Jacob Kers, 2022

clear all
curpth=pwd;
outpath=[curpth, '\text_box_autogen\'];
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

for bxi=1:Boxes.count
    clc
    box_jpg=char(Boxes.box_title(bxi));
    box_title=[box_jpg(1:end-4)];
    box_text=char(Boxes.box_text(bxi));
    diary([outpath,box_title,'.txt']);
    %disp(box_title(1:end-4));
    disp(box_text);
    diary off;
    pause(0);
end
%% loop 2 to transfer new titles to excel

for bxi=1:Boxes.count
    box_jpg=char(Boxes.box_title(bxi));
    box_title=[box_jpg(1:end-4)];  
    disp(box_title);    
end


function caption=Evaluate_caption_file(content,HeaderLabel)
%This function evaluates a piece of text for
%work entries. 
    unfinished=0;
    lc=length(content);  
    cnt=0;
    for kk=1:lc-1  %read in all lines to find line indices of captions
        lne=(char(content(kk)));  %this is the current line
        lne_nxt=(char(content(kk+1)));
        %various text to recognize comments         
        foundcaption=strfind(lne,HeaderLabel); %  'jpg'    
        if length(foundcaption)>0 %found a caption!
            box_title=lne;
            box_text=lne_nxt(1:end);
            isokay=isempty(strfind(box_text,'XXX')); 
            if isokay
                caption.isok=isempty(strfind(box_text,'XXX')); 
                cnt=cnt+1;
                caption.count=cnt; 
                caption.lineindex(cnt)=kk;
                caption.box_title(cnt)={box_title};
                caption.box_text(cnt)={box_text};
                words_idx=(strfind(box_text,blanks(1)));
                %indices of lines          
                caption.charactercount(cnt)=length(box_text);
                caption.wordcount(cnt)=length(words_idx);
                dum=1;
            else
                unfinished=unfinished+1;
            end                
        end  
    end
%     disp('finished')
%     disp(cnt);
%     disp('unfinished')
%     disp(unfinished);
    dum=1;
    
   
