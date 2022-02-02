function find_and_save_context_text
%Read a large text file (asted from word) to find descriptions of jpg art
%allows easy editing in word




%Jacob Kers, 2022
clear all
curpth=pwd;
outpath=[curpth, '\text_ctx_autogen\'];
if isdir(outpath), 
    rmdir(outpath, 'S'); 
else
    mkdir(outpath); 
end


nm='pre_ctx_texten.txt';
filecontent=textread(nm, '%s', 'delimiter', '\n','whitespace', '');                   
Contexts=Evaluate_context_file(filecontent,'.txt');

for bxi=1:Contexts.count
    clc
    context_txt=char(Contexts.artfilename(bxi));
    context_title=[context_txt(1:end-4)];
    context_text=char(Contexts.text{bxi});
    diary([outpath,context_title,'.txt']);
    disp(context_text);
    diary off;
    pause(0);
end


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
                    thisline=(char(content(stopline)))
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
    
   
