function DB0251_ResaveWorkSelection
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
savit=1;
shoit=0;
close all;
InPath='C:\Users\jkerssemakers\Dropbox\JK_Art_recent\2021_ArtDataBaseWebsite\';
ImageSourcePath='C:\Users\jkerssemakers\Dropbox\JK_Art_recent\2021_ArtDataBaseWebsite\DataBase_Works\';
ImageOutPath='C:\Users\jkerssemakers\Dropbox\JK_Art_recent\Continuous\matlab_art_output\2021_Selected_Works\';
%if isdir(ImageOutPath), rmdir(ImageOutPath,'s');  end
mkdir(ImageOutPath);

%source database
sourcefile='Jacob KerssemakersArtDatabase.xlsx';



%identify headers
%% get deailed info for experiment
[numdat,txtdat]=xlsread(strcat(InPath,sourcefile));

 [catnumbers,catstrings]=xlsread(strcat(InPath,sourcefile));
  [~, ~,entries]=fetch_entries(catnumbers,catstrings);
 
 switch 1
    case 1,row_candidates=find(entries.Ranking>3); 
    case 2, row_candidates=find((strcmp(entries.Technique,'B/W Drawing')&(entries.Ranking>=3))); 
    case 5, row_candidates=find((strcmp(entries.Type,'panorama'))&(strcmp(Technique,'B/W Drawing')));             
    case 6, row_candidates=find((strcmp(entries.Type,'science'))); 
    case 7,  row_candidates=find((strcmp(entries.Type,'other'))&...
                  (strcmp(Place,'Academy/Course')));
    case 8,  row_candidates=find((strcmp(entries.Type,'Panorama'))&(strcmp(Technique,'Oil/Acrylic')));  
    case 9, row_candidates=find((strcmp(Place,'Scilly')));
    case 11,row_candidates=find(strcmp(entries.Type,'portrait/model')&(Ranking==0)); 
    case 12,row_candidates=find(strcmp(entries.Type,'postcard')&(entries.Ranking>60)); 
    case 13, row_candidates=find((strcmp(entries.Type,'quicknotes'))&strcmp(entries.Place,'Frankrijk'));  
    case 14, row_candidates=find((strcmp(Place,'Den Haag')));
        
        
 end
 LC=length(row_candidates);
 if 0
    [~,shuffle_idx]=sort(rand(1,LC));
    row_candidates=row_candidates(shuffle_idx);  %pick at random
 end

 
 
 
 for  ii=1:LC
     idx=row_candidates(ii);    
     disp(strcat('entry',num2str(ii),'of',num2str(LC)));
     FileName=char(entries.FileNames(idx));
     FileNameOut=char(FileName);
     outpathfilname=strcat(ImageOutPath,FileNameOut);
     %check if it already exists in outpath, i.e. was done
     if ~isfile(outpathfilname)
     outim=imread(strcat(ImageSourcePath,FileName));    
     if 1
    %DBinfo
        DB_props_thisim.Type=entries.Type(idx);
        DB_props_thisim.Technique=entries.Technique(idx); 
        outim=Enhance_it_usingDB(double(outim),DB_props_thisim);
     end
     
     if shoit
         imshow(outim);
         pause(0.2);   
         title(FileName)
     end
     
     
     disp(FileNameOut);  
     if savit
        imwrite(outim, outpathfilname, 'jpg','Quality',100);      
     end
     end
 end
dum=1;

 
