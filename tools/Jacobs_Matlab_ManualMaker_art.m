function Jacobs_Matlab_ManualMaker_art
%JWJK_C*:--------------------------------------------------------
%Summary: Auto-generate file comments
%
%Description
%This tool is intended to build an auto-updating quicksheet for use of custom code packages 
% The program searches all m.files in a project directory for any
%piece of text betwen two taglines 

%These lines are used to indicate function descriptions or important sections 
% for example to find back places where data is saved. 

%% Format (start and stop lines should be strict; spaces are functional in
%Markdown to separate paragraphs. parameters are automatically fetched
%J[]----[add JWJK_:ABCorC*]----------------------------------------------------
% ### Title, to replace
% description: this should be a concise summary of what the function aims to do
%    
% approach: this should be a more step-by-step technical description.    
%* step 1
%* step 2
%     
% references: Jacob Kerssemakers, Cees Dekker Lab, Delft (2020--)
%:J[]-----[add JWJK_:ABCorC*]------------------------------------------------

%% sections are sorted as follows:
%  A: main programs: project-specific shell programs
%  B: secondary programs are project-specific sub-programs 
%  C: tools are small sub-functions')
%  C* favorite tools" are handy sub-functions of common interest

%Input: pre-set choice of project directories, below in 'Work_project'
%since the person of the reasearcher is the most stable factor, I use this
%as label. option: do_singledir=0: all subdirectory content is added,
%otherwise not.

%Output: data-stamped text files in the respective directories. 
%When copied&pasted in a github readme.md, it reads in a convenient format

%
%References: written by Jacob Kerssemakers, 2014. Last update nov 2020 
%:JWJK_C*-------------------------------------------------------------------


researcher='Jacob_Art';

[mainprojectdir,projectdirlist,init]=Work_project(researcher);
        
for pr=1:length(projectdirlist)
    clc
    disp('AUTO-GENERATED CODE DESCRIPTION');
    disp('Jacob Kerssemakers')
    disp(date);
    projectname=projectdirlist{pr};
    matlabsubpaths={''};   
    singledir=[mainprojectdir, projectname, '\']; 
    do_singledir=init.do_singledir;  %Use this if you want to search one directory, no subdirectories

    dt = datestr(now, 'mmmm_dd_yyyy_HH_MM');
    reportname_full=Replace_slash(['README_details_',researcher, '_', projectname,'_',dt]);
    outer_pore_data=Replace_slash(['README_code_annotations']);
    nm=strcat(singledir,outer_pore_data); 
    if isfile([nm,'.md']), delete([nm,'.md']); end
    diary([nm,'.md']);    

    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    disp(reportname_full);
    disp('__________________________________________________________');
    disp('This text lists all annotated comment sections in the code from this directory.   ');
    disp('Order of listing:'   );
    disp('* main: project-specific shell programs');  %A
    disp('* secondary: project-specific sub-programs'); %B 
    disp('* tools: small general-use sub-functions'); %C
    disp('* favorite tools'); %C
    disp('_________________________________________________________');
    disp('       ');
    Headers=[{'A'} , {'B'}, {'C'}, {'C*'}];  
    display_options=[{'# Function list'} , {'# Full description'}];  
    %Headers=[{'A'},{'B'}];  
    %these terms label comments; to be searched in that order
    NHeaders=length(Headers);

    progdir=pwd;
    Nsubdirs=length(matlabsubpaths);

    if do_singledir, lp=1;end
    for dd=1:length(display_options)
        display_option=display_options{dd};
        disp(' ');
        disp(display_option);
        totalcodelines=0;
        totalcharcount=0;
        totalfunctioncount=0;
        foundmatches=0;
        
        
        % (the following loop section should have the possibility for a 'dry run' so empty categories can be swapped)
        for hh=1:NHeaders
            HeaderLabel=char(Headers(hh));
            switch HeaderLabel
                case 'A', titleheader='## Main analysis:';    
                case 'B', titleheader='## Sub analysis:';    
                case 'C', titleheader='## Tools:' ; 
                case 'C*', titleheader='## Favorite tools:' ; 
            end    
            disp(' ');
            disp('________________');           
            disp(titleheader);
            disp(' ');
            

            for ii=1:Nsubdirs %for all subdirpaths
                p = genpath(char(strcat(singledir,matlabsubpaths(ii)))); 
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
                        FilNames=dir('*.m');
                        lm=length(FilNames);
                        for j=1:lm  %for all matlab files found
                            nm=FilNames(j).name;
                            xx=strfind(nm, '._');
                            if length(xx)<1
                                filecontent=textread(nm, '%s', 'delimiter', '\n','whitespace', '');                   
                                mfilestruct=Evaluate_m_File(filecontent,HeaderLabel);
                                totalcodelines=totalcodelines+mfilestruct.mfilelength;
                                totalcharcount=totalcharcount+mfilestruct.charactercount;
                                totalfunctioncount=totalfunctioncount+mfilestruct.functioncount;
                                foundmatches=foundmatches+mfilestruct.tagline_number;
                                Evaluate_functions_in_mfile(filecontent,mfilestruct,titleheader,display_option);
                            end
                        end
                        oldi=nwi;
                        cd(progdir);
                    end     
                end
            end
        end
    end

    
    disp(' ');
    disp('# Summary');
    disp(strcat('Matlab code associated with project:',singledir));
    disp(' ');
    disp(['Generated by Jacobs_Matlab_ManualMaker; date:',dt]);
    disp(' ');
    disp(['Run from local dir: ' pwd]);
    disp(strcat('* number of searched characters:',num2str(totalcharcount)));
    disp(strcat('* number of searched code lines:',num2str(totalcodelines)));
    disp(strcat('* number of searched functions:',num2str(totalfunctioncount)));
    disp(strcat('* number of included descriptions:',num2str(foundmatches)));
    disp(' ');
    disp('__________________________________________________________');
    diary off
end

function mfilestruct=Evaluate_m_File(content,HeaderLabel)
%This function evaluates a piece of matlab code 'content' for
%matlab functions, comments etc. It is intended to allow the user to see if
%functions are of interest to store separately.
   
    mfilestruct.tagline_number=0;        %number of taglines found
    mfilestruct.tagline_start=[];        %sets start line nrs. of sections enclosed by taglines
    mfilestruct.tagline_end=[];          %sets end line nrs. of sections enclosed by taglines
    lc=length(content);
    mfilestruct.mfilelength=lc;
    mfilestruct.charactercount=0;
    mfilestruct.functioncount=0;
    for k=1:lc  %read in all lines
        lne=(char(content(k)));  %this is the current line 
        mfilestruct.charactercount=mfilestruct.charactercount+length(lne);
        %various text to recognize comments
       StartLabel=strcat('JWJK_',HeaderLabel,':');
       StopLabel=strcat(':','JWJK_',HeaderLabel);
       instructstart=strfind(lne, StartLabel);              
       instructstop=strfind(lne, StopLabel);        
       
        foundfunction=strfind(lne,'function');
        commentline=strfind(lne,'%');
        if length(foundfunction)>0 & isempty(commentline)
            mfilestruct.functioncount=mfilestruct.functioncount+1;
        end
        if length(instructstart)>0  %found the sentence   
                mfilestruct.tagline_number=mfilestruct.tagline_number+1;
                mfilestruct.tagline_start=[mfilestruct.tagline_start k]; 
        end  
        if length(instructstop)>0  %found the sentence             
            %mfilestruct.tagline_number=mfilestruct.taglinenumber+1;
            mfilestruct.tagline_end=[mfilestruct.tagline_end k]; 
        end  
    end
    mfilestruct.tagline_start=[mfilestruct.tagline_start lc];
    mfilestruct.tagline_end=[mfilestruct.tagline_end lc];
   
    
    
function Evaluate_functions_in_mfile(filecontent,mfilestruct,titleheader,display_option);
%This function takes function-headered sections of code out of a file; the
%user can decide to watch it and to judge its uefullness. JacobKers2014
%mfilestruct.functionnumber       %number of functions found
%mfilestruct.functionheaderlines  %line indices, including the last line
flines=mfilestruct.tagline_start;
flines_end=mfilestruct.tagline_end;
f=flines(end);
for ii=1:length(flines)-1;
    switch display_option
        case '# Full description'            
            msg0=char(filecontent(flines(ii)-1));
            [outparams, functionname, inparams]=split_function_call(msg0); 
            [~,sourcename,~]=split_function_call(char(filecontent(1)));
            disp(' ')
            %Display the instruction lines:
            for k=flines(ii)+1:flines_end(ii)-1  
                  msg3=char(filecontent(k));
                  prc = strfind(msg3, '%');
                  if ~isempty(k), msg3(prc)=[]; end
                  disp(msg3);
            end
            disp(' ')
            %Display details references:
            disp(['Name: ', functionname]);
            disp(' ')
            disp(['Parameters in: ' ,inparams]);
            disp(' ')
            disp(['Parameters out: ' ,outparams]);
            disp(' ')
           
            msg1=strcat('code reference: ',sourcename, ' line:',num2str(flines(ii)),' '); 
            disp(msg1);
            disp('__________________________________________________________ ');         
            for jj=1:1,disp(' ');end
            case '# Function list'
                msg0=strcat(char(filecontent(flines(ii)-1)));  %function call line
                [outparams, functionname, inparams]=split_function_call(msg0);        
                if ~isempty(functionname), disp(['* ' functionname]); end
    end       
    end  

 function [outparams, functionname, inparams]=split_function_call(calltext);
 %split the function call
 idx0=strfind(calltext, 'function'); 
 idx1=strfind(calltext, '=');
 
 %get output parameters
 if ~isempty(idx1)
    outparams=calltext(idx0+8:idx1-1);
    idx2a=strfind(outparams, '[');
    idx2b=strfind(outparams, ']');
    if ~isempty(idx2a) %mutiple output
      outparams=outparams(idx2a+1:idx2b-1);     
    end  %no input
 else  %no output
     outparams='no output';
 end
 
 %get input
 idx3a=strfind(calltext, '(');
 idx3b=strfind(calltext, ')');
 
 if ~isempty(idx3a)
     if ~isempty(idx1)   %with 'output=' 
        functionname=calltext(idx1+1:idx3a-1);
        inparams=calltext(idx3a+1:idx3b-1);
     else                %no output
         %first text after word function
         functionname=calltext(idx0+9:idx3a-1);
         inparams=calltext(idx3a+0:idx3b-1);
     end
     
 else  %no input
     if ~isempty(idx1)  
              functionname=calltext(idx1+1:end);
     else %no output
         functionname=calltext(idx0+9:end);
     end
     inparams='no input';
 end
 
 dum=1;
 
 function [mainprojectdir,projectdirlist,init]=Work_project(researcher);
%set paths to be worked for this project
%paste directories and your search string (no *wildcards*)
switch researcher 
    case 'Jacob_Art'
    init.do_singledir=0;
    mainprojectdir=swap_path('Dropbox\JK_Art_recent\Continuous\matlab_art\');
    projectdirlist=[{'2021_PageBuilder'},  {'2022_Wielmaker'},  {'2020_DataBase_programs'}];
end
 
function outstring=Replace_slash(instring)
if nargin<1
    instring='jacob_test_1'
end
outstring=instring;
idx=strfind(instring, '\');
if~isempty(idx)
    outstring(idx)='-';
end


