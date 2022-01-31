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

for bxi=1:Boxes.count
    clc
    box_jpg=char(Boxes.artfilename(bxi));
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
    box_jpg=char(Boxes.artfilename(bxi));
    box_title=[box_jpg(1:end-4)];  
    disp(box_title);    
end


function Box=Evaluate_caption_file(content,HeaderLabel)
%This function evaluates a piece of text for
%work entries. 
    unfinished=0;
    lc=length(content);  
    cnt=0;
    for kk=1:lc-1  %read in all lines to find line indices of captions
        lne_1=(char(content(kk)));  %this is the current line
        lne_2=(char(content(kk+1)));
        %various text to recognize comments         
        foundcaption=strfind(lne_1,HeaderLabel); %  'jpg'    
        if length(foundcaption)>0 %found a caption!
            box_title=lne_1;
            box_text=lne_2(1:end);
            isokay=isempty(strfind(box_text,'XXX')); 
            if isokay
                cnt=cnt+1;
                lne_3=(char(content(kk+2)));  %type                
                lne_4=(char(content(kk+3)));  %ranking
                Box.artfilename(cnt)={box_title};
                Box.boxtitle(cnt)={'to be titled'};
                Box.type(cnt)=lne_3(1);
                Box.ranking(cnt)=num2str(lne_4(1));
                Box.isok(cnt)=isempty(strfind(box_text,'XXX'));                
                Box.count=cnt; 
                Box.lineindex(cnt)=kk;
                Box.box_text(cnt)={box_text};
                words_idx=(strfind(box_text,blanks(1)));
                %indices of lines          
                Box.charactercount(cnt)=length(box_text);
                Box.wordcount(cnt)=length(words_idx);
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
    
   
