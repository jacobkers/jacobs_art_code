function A_100FindArtCaption(projectpath,do_singledir);
%JWJK_A:-------------------------------------------------------------------
%Find captins in text files:
%output a list of: filenames.jpg; equallylong list of caption file names;
%equally long list of start and stop lines.

%later use these lists to link the file names to specific pieces of text!
%------------------------------------------------------------[JK14]
%
%Input
%
%Output
%
%References
%
%:JWJK_A-------------------------------------------------------------------
%JWJK_Tags:
%JWJK_Tags:




clc
clear all
disp('AUTO-GENERATED Notes');
disp('Jacob Kerssemakers')
disp(date);

if nargin <2
%header file
do_singledir=0;  %Use this if you want to search one directory, no subdirectories
%paste directories and your search string (no *wildcards*)
projectpath='D:\jkerssemakers\_Recent\JK Art\2019_01 Transcripten Whatsapp\';
matlabsubpaths={''};   

switch 1
    case 1, singledir=...  
    'D:\jkerssemakers\_Recent\JK Art\2019_01 Transcripten Whatsapp\';
    case 2, singledir=...  
    'D:\jkerssemakers\_Recent\JK Art\2019_01 Transcripten Whatsapp\';
end
end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


disp('------------------------------');
disp('Order of listing:');
disp('Main programs: project-specific shell programs.');  %A
disp('Secondary programs are project-specific sub-programs.'); %B 
disp('Ternary programs or "Tools" are sub-functions of common interest.'); %C
disp('------------------------------');
disp('       ');
Headers=[{'jacobkerssemakers:'} , {'varia'} {'C'}];   
%these terms label comments; to be searched in that order
NHeaders=length(Headers);
totalcodelines=0;
totalcharcount=0;
totalfunctioncount=0;
progdir=pwd;
Nsubdirs=length(matlabsubpaths);
foundmatches=0;
if do_singledir, lp=1;end

for hh=1:NHeaders
    HeaderLabel=char(Headers(hh));
    switch HeaderLabel
        case 'works', titleheader='jacobkerssemakers: ';    
        case 'varia', titleheader='Algemene Notities';    
        case 'C', titleheader='TERNARY PROGRAMS ("TOOLS") , NOTES AND OTHER'           
    end         
    for ii=1:Nsubdirs %for all subdirpaths
        p = genpath(char(strcat(projectpath,matlabsubpaths(ii)))); 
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
                FilNames=dir('*.txt');
                lm=length(FilNames);
                for j=1:lm  %for all matlab files found
                    nm=FilNames(j).name;
                    xx=strfind(nm, '._');
                    if length(xx)<1
                        filecontent=textread(nm, '%s', 'delimiter', '\n','whitespace', '');                   
                        mfilestruct=Evaluate_caption_File(filecontent,HeaderLabel);
                        totalcodelines=totalcodelines+mfilestruct.mfilelength;
                        totalcharcount=totalcharcount+mfilestruct.charactercount;
                        totalfunctioncount=totalfunctioncount+mfilestruct.functioncount;
                        foundmatches=foundmatches+mfilestruct.tagline_number;
                        Evaluate_functions_in_mfile(filecontent,mfilestruct,titleheader);
                    end
                end
                oldi=nwi;
                cd(progdir);
            end     
        end
    end
end

disp(strcat('Matlab code associated with project:',projectpath));
disp(' ');
disp(strcat('number of characters:',num2str(totalcharcount)));
disp(strcat('number of code lines:',num2str(totalcodelines)));
disp(strcat('number of functions:',num2str(totalfunctioncount)));
disp(strcat('number of comment matches:',num2str(foundmatches)));





function caption_filestruct=Evaluate_caption_File(content,HeaderLabel)
%This function evaluates a piece of matlab code 'content' for
%matlab functions, comments etc. It is intended to allow the user to see if
%functions are of interest to store separately.
   
    caption_filestruct.tagline_number=0;        %number of taglines found
    caption_filestruct.tagline_start=[];        %sets start line nrs. of sections enclosed by taglines
    caption_filestruct.tagline_end=[];          %sets end line nrs. of sections enclosed by taglines
    lc=length(content);
    caption_filestruct.mfilelength=lc;
    caption_filestruct.charactercount=0;
    caption_filestruct.functioncount=0;
    for k=1:lc  %read in all lines to find line indices of captions
        lne=(char(content(k)));  %this is the current line 
        caption_filestruct.charactercount=caption_filestruct.charactercount+length(lne);
        %various text to recognize comments    
       
        foundcaption=strfind(lne,HeaderLabel);
       
        if length(foundcaption)>0 & isempty(commentline)
            caption_filestruct.captioncount=caption_filestruct.functioncount+1;
        end
        if length(instructstart)>0  %found the sentence   
                caption_filestruct.tagline_number=caption_filestruct.tagline_number+1;
                caption_filestruct.tagline_start=[caption_filestruct.tagline_start k]; 
        end  
        if length(instructstop)>0  %found the sentence             
            %mfilestruct.tagline_number=mfilestruct.taglinenumber+1;
            caption_filestruct.tagline_end=[caption_filestruct.tagline_end k]; 
        end  
    end
    caption_filestruct.tagline_start=[caption_filestruct.tagline_start lc];
    caption_filestruct.tagline_end=[caption_filestruct.tagline_end lc];
   
    
    
function Evaluate_functions_in_mfile(filecontent,mfilestruct,titleheader);
%This functiom takes function-headered sections of code out of a file; the
%user can decide to watch it and to judge its uefullness. JacobKers2014

%mfilestruct.functionnumber       %number of functions found
%mfilestruct.functionheaderlines  %line indices, including the last line

flines=mfilestruct.tagline_start;
flines_end=mfilestruct.tagline_end;
f=flines(end);
for i=1:length(flines)-1;
    disp('------------------------------------------------------------- ');
    disp(titleheader);
    disp(' ');
    for k=flines(i)+1:flines_end(i)-1  %Display the instruction lines
      msg3=char(filecontent(k));
      prc = strfind(msg3, '%');
      if ~isempty(k), msg3(prc)=' ';, end
      disp(msg3);
    end
    disp(' ');
    msg1=strcat(' Source code: ',...
                char(filecontent(1)),...
                ' line:',...
                num2str(flines(i)),...
                ' '); 
    disp(msg1);
    disp(' --------------------------------------------------------------------------');
    for jj=1:2,disp(' ');end
end  


function Manual_Template_Kers2017
%JWJK_A:-------------------------------------------------------------------
%Title(replace)
%
%Summary
% This Template:
% Aim: sort section of text in ‘M&M style
% A: project specific ‘shell’ programs
% B: project-specific sub-programs
% C; basic functions, common tools
%
%Approach
%
%Input
%
%Output
%
%References
%
%:JWJK_A-------------------------------------------------------------------
%JWJK_Tags:
%JWJK_Tags:

