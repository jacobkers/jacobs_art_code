function find_and_save_box_text
%Read a large text file (asted from word) to find descriptions of jpg art
%allows easy editing in word
%Jacob Kers, 2022
UNDER CONSTRUCTION
clear all
curpth=pwd;
outpath=[curpth, '\text_ctx_autogen\'];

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
    for kk=1:lc-3  %read in all lines to find line indices of captions
        lne_1=(char(content(kk)));  %this is the current line
        lne_3=(char(content(kk+2)));
        %various text to recognize comments         
        foundcaption=strfind(lne_1,HeaderLabel); %  'jpg'    
        if length(foundcaption)>0 %found a caption!
            box_title=lne_1;
            box_text=lne_3(1:end);
            isokay=isempty(strfind(box_text,'XXX')); 
            if isokay
                cnt=cnt+1;
                lne_2=(char(content(kk+1)));  %titel
                lne_4=(char(content(kk+3)));  %type                
                lne_5=(char(content(kk+4)));  %ranking
                Box.artfilename(cnt)={box_title};
                Box.boxtitle(cnt)={lne_2};
                Box.type(cnt)=lne_4(1);
                Box.ranking(cnt)=num2str(lne_5(1));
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
    
   
