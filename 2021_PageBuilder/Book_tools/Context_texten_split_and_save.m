function Context_texten_split_and_save
%Read a large text file (as pasted from word) to find descriptions of jpg art
%allows easy editing in word

%Jacob Kers, 2022
clear all
curpth=pwd;
textpath=[curpth, '\Book_texts\'];
outpath=[textpath, 'text_ctx_all\'];
if isdir(outpath), 
    rmdir(outpath, 'S'); 
else
    mkdir(outpath); 
end

nm='Context_texten_pre_assembled.txt';
filecontent=textread([textpath,nm], '%s', 'delimiter', '\n','whitespace', ''); 
filecontent=clean_content(filecontent);
Context=Evaluate_context_file(filecontent,'.txt');

for bxi=1:Context.count
    clc
    context_txt=char(Context.artfilename(bxi));
    context_title=[context_txt(1:end-4)];
    context_text=char(Context.text{bxi});
    diary([outpath,context_title,'.txt']);
    disp(context_text);
    diary off;
    pause(0);
end

filnames=[];
chapters=[];
sections=[];
codes=[]
wordcount=[];

%% loop 2 to transfer new titles to excel
for bxi=1:Context.count
    
    chapters=[chapters ; {char(Context.chapter(bxi))}];
    sections=[sections ; {char(Context.section(bxi))}];
    codes=[codes ; Context.code(bxi)];
    filnames=[filnames ; {char(Context.artfilename(bxi))}];    
    wordcount=[wordcount ; Context.wordcount(bxi)];
end
target_excel=[outpath,'context_list.xlsx']
columnnames=[{'chapters'}, ...
{'setion'}, {'code'}, {'filename'}, {'wordcount'}];

%excel   format
xlswrite(target_excel,columnnames,'Sheet1','A1');
xlswrite(target_excel,chapters,'Sheet1','A2');
xlswrite(target_excel,sections,'Sheet1','B2');
xlswrite(target_excel,codes,'Sheet1','C2');
xlswrite(target_excel,filnames,'Sheet1','D2');
xlswrite(target_excel,wordcount,'Sheet1','E2');


function Context=Evaluate_context_file(content,HeaderLabel)
%This function evaluates a piece of text for
%work entries.
% Ctx_CURSUS Les.txt
% Geen Verhaal
% CURSUS
% School
% Begin TEXT
% Te pruimen werken van lessen, cursussen en opleidingen
% Einde TEXT
    unfinished=0;
    lc=length(content);  
    cnt=0;
    for kk=1:lc-3  %read in all lines to find line indices of captions
        lne_1=(char(content(kk)));  %this is the current line       
        %various text to recognize comments         
        foundcaption=strfind(lne_1,HeaderLabel); %  'jpg'    
        if length(foundcaption)>0 %found a caption!
            ctx_title=lne_1;
                cnt=cnt+1;
                %find text start and stop
                foundtextstart=0;  foundtextstop=0;
                startline=kk;
                while ~foundtextstart
                    thisline=(char(content(startline)))
                    foundtextstart=~isempty(strfind(thisline,'Begin TEXT'));
                    startline=startline+1;
                end
                stopline=startline;
                while ~foundtextstop
                    stopline=stopline+1;
                    thisline=(char(content(stopline)));
                    foundtextstop=~isempty(strfind(thisline,'Einde TEXT'));
                end
                stopline=stopline-1;
                lne_2=content(kk+1);  %hoofdstuk
                lne_3=content(kk+2); %context code
                lne_4=content(kk+3);  %section title        
                lines=content(startline:stopline);  %section
                Context.artfilename(cnt)={ctx_title};
                Context.chapter(cnt)=lne_2;
                Context.code(cnt)=lne_3;
                Context.section(cnt)=lne_4;                
                Context.count=cnt; 
                Context.lineindex(cnt)=kk;
                Context.text{cnt}=lines;
                wordcount=0;
                for Li=1: length(lines)
                    subline=lines(Li);
                    words_idx=(strfind(char(subline),blanks(1)));
                    wordcount=wordcount+length(words_idx);
                end
                Context.wordcount(cnt)=wordcount;
                
                dum=1;                
        end  
    end
    dum=1;
    
   
