function Box_texten_split_and_save
%Read a large text file (asted from word) to find descriptions of jpg art
%allows easy editing in word
%Jacob Kers, 2022

clear all
curpth=pwd;
textpath=[curpth, '\Book_texts\'];
outpath=[textpath, 'text_box_all\'];
if isdir(outpath), 
    rmdir(outpath, 'S'); 
else
    mkdir(outpath); 
end
nm='Box_texten_pre_assembled.txt';
filecontent=textread([textpath,nm], '%s', 'delimiter', '\n','whitespace', '');  
filecontent=clean_content(filecontent);

Boxes=Evaluate_caption_file(filecontent,'.jpg');

for bxi=1:Boxes.count
    clc
    box_jpg=char(Boxes.artfilename(bxi));
    box_filname=[box_jpg(1:end-4)];
    box_text=char(Boxes.box_text(bxi));
    diary([outpath,box_filname,'.txt']);
    %disp(box_title(1:end-4));
    disp(box_text);
    diary off;
    pause(0);
end
filnames=[];
titles=[];
ranking=[];
types=[];
wordcount=[];
%% loop 2 to transfer new titles to excel
for bxi=1:Boxes.count
    filnames=[filnames ; {char(Boxes.artfilename(bxi))}]; 
    titles=[titles ; {char(Boxes.boxtitle(bxi))}];
    types=[types ; {char(Boxes.type(bxi))}];
    ranking=[ranking ; Boxes.ranking(bxi)];
    wordcount=[wordcount ; Boxes.wordcount(bxi)];
end
use_it=ones(Boxes.count,1);
target_excel=[outpath,'box_list.xlsx']
columnnames=[{'naam'}, ...
{'titel'},     {'ranking'}, {'use_it'}, {'type'}, {'wordcount'}];

%excel   format
xlswrite(target_excel,columnnames,'Sheet1','A1');
xlswrite(target_excel,filnames,'Sheet1','A2');
xlswrite(target_excel,titles,'Sheet1','B2');
xlswrite(target_excel,ranking,'Sheet1','C2');
xlswrite(target_excel,use_it,'Sheet1','D2');
xlswrite(target_excel,types,'Sheet1','E2');
xlswrite(target_excel,wordcount,'Sheet1','F2');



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
        jpg_i=strfind(lne_1,HeaderLabel); %  'jpg'    
        if length(jpg_i)>0 %found a caption!
            box_title=lne_1(1:jpg_i+length(HeaderLabel)-1);
            disp(box_title);
            box_text=lne_3(1:end);
            has_text=isempty(strfind(box_text,'XXX'));
            if has_text
                cnt=cnt+1;
                lne_2=(char(content(kk+1)));  %titel
                lne_4=(char(content(kk+3)));  %type                
                lne_5=(char(content(kk+4)));  %ranking
                Box.artfilename(cnt)={box_title};
                Box.boxtitle(cnt)={lne_2};
                Box.type(cnt)={lne_4(1)};
                lne_5
                Box.ranking(cnt)=str2num(lne_5);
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
    
   
