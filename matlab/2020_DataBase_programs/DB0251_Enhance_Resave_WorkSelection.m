function DB0251_Enhance_Resave_WorkSelection
%JWJK_A:-------------------------------------------------------------------
%keyword-selection of  works
%
%Summary: his function reads my full art database; loads an image from one year; finds the
%corresponding row;  write  results to
%command line
%
%Input: images, excel database
%
%Output: command line: index&ranking, to be pasted to buffer excel
%
%References: %Jacob Kers 2017 %
%:JWJK_A-------------------------------------------------------------------

% assembly
% panorama
% postcard
% urban
% land
% science
% animal
% portrait/model
% objects
% seaside
% 3D
%------------------------------------------------------------------------
loadit=1;
savit=1;
shoit=0;
enhance_it=0;
write_cat=1;
scale_it=0; %max size any direction
close all;

sourcetype='Works';
%sourcetype='Examples';  %'Works'
%sourcetype='Manual';
InPath=swap_path('Dropbox\JK_Art_recent\Continuous\2038_ArtDataBaseWebsite\');
curpath=pwd; cd ..,cd('tools'); addpath(pwd); addpath(curpath);

switch sourcetype
    case 'Works', 
        ImageSourcePath=swap_path('Dropbox\JK_Art_recent\Continuous\2038_ArtDataBaseWebsite\DataBase_Works\');
        ImageOutPath=swap_path('C:\Users\jkerssemakers\Dropbox\JK_Art_recent\Continuous\art_code_output\2026_Selected_Works\');
    case 'Examples', ImageSourcePath='C:\Users\jkerssemakers\Dropbox\JK_Art_recent\2021_ArtDataBaseWebsite\Examples\';
        ImageOutPath='C:\Users\jkerssemakers\Dropbox\JK_Art_recent\Continuous\matlab_art_output\2021_Selected_Works\';
        ImageOutPath='C:\Users\jkerssemakers\Dropbox\JK_Art_recent\Continuous\matlab_art_output\2021_Selected_Works\';
    case 'Manual', 
        ImageSourcePath=uigetdir(InPath); 
        ImageSourcePath=[ImageSourcePath '\'];
        ImageOutPath=[ImageSourcePath 'Enhanced\']; 
end



if isdir(ImageOutPath), rmdir(ImageOutPath,'s');  end
mkdir(ImageOutPath);

%source database
sourcefile='Jacob KerssemakersArtDatabase.xlsx';


%identify headers
%% get deailed info for experiment
[numdat,txtdat]=xlsread(strcat(InPath,sourcefile));

 [catnumbers,catstrings]=xlsread(strcat(InPath,sourcefile));
  [~, ~,all_entries]=fetch_entries(catnumbers,catstrings,'Book_All');
 
%two options to get the names:
cur_code_pth=pwd; 
if (strcmp(sourcetype, 'Examples'))|(strcmp(sourcetype, 'Manual'))   %raw mode: read all in buffer dir    
    cd(ImageSourcePath);  %go to image directory
    names_struct=dir('*.*g');
    NameList=cell(length(names_struct),1);
    for nmi=1:length(names_struct)
        NameList{nmi,1}=names_struct(nmi).name;
    end
    cd(cur_code_pth);
else %use DB

 switch 16
    case 1, row_candidates=find(all_entries.Ranking>2); 
    case 2, row_candidates=find((strcmp(all_entries.Technique,'B/W Drawing')&(all_entries.Ranking>=3))); 
    case 5, row_candidates=find((strcmp(all_entries.Type,'panorama'))&(strcmp(Technique,'B/W Drawing')));             
    case 6, row_candidates=find((strcmp(all_entries.Type,'science'))); 
    case 7,  row_candidates=find((strcmp(all_entries.Type,'other'))&...
                  (strcmp(Place,'Academy/Course')));
    case 8,  row_candidates=find((strcmp(all_entries.Type,'Panorama'))&(strcmp(Technique,'Oil/Acrylic')));  
    
    case 9, row_candidates=find((strcmp(all_entries.Place,'Scilly'))& strcmp(all_entries.Sold,'n') & ~strcmp(all_entries.Type,'quicknotes'));
    
    case 11,row_candidates=find(strcmp(all_entries.Type,'portrait/model')&(Ranking==0)); 
    case 12,row_candidates=find(strcmp(all_entries.Type,'postcard')&(all_entries.Ranking>60)); 
    case 13, row_candidates=find((strcmp(all_entries.Type,'quicknotes')));  
     case 14, row_candidates=find((strcmp(all_entries.Place,'Berlijn')) & all_entries.Ranking>1);    
    case 15, row_candidates=find(strcmp(all_entries.Sold,'y'));  
    case 16, row_candidates=find((all_entries.Mains==1) & strcmp(all_entries.Sold,'n')); 
    case 17, row_candidates=find((strcmp(all_entries.Type,'assembly')));
 end
   NameList=all_entries.FileNames(row_candidates);  
 
 
end
 
 entries=Collect_DB_props(NameList,all_entries);
 LC=length(NameList);
 clc;
 
 for  idx=1:LC    
     
     FileName=char(entries.FileNames(idx));
     FileNameOut=char(FileName);
     outpathfilname=strcat(ImageOutPath,FileNameOut);
     %check if it already exists in outpath, i.e. was done
     if loadit
         if exist(outpathfilname)~=2
             outim=imread(strcat(ImageSourcePath,FileName));
             if scale_it>0
                 outim=Scale_it(outim,scale_it,scale_it);
             end
             if enhance_it
            %DBinfo
                DB_props_thisim.Type=entries.Type(idx);
                DB_props_thisim.Technique=entries.Technique(idx); 
                outim=Enhance_it_usingDB(double(outim),DB_props_thisim);
             end
             
             if shoit,          imshow(outim);    pause(0.2);    title(FileName)
             end

             if savit, imwrite(outim, outpathfilname, 'jpg','Quality',100);      
             end
         end
     end
     if write_cat, catline=Write_catalogue_line(idx,entries,idx);
                   disp(catline);
     else          disp(strcat(FileNameOut ,'_entry',num2str(idx),'of',num2str(LC)));
     end
 end
dum=1;

 
