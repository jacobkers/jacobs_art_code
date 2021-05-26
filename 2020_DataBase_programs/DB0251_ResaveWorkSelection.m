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

sourcetype='Works';
sourcetype='Examples';  %'Works'
InPath='C:\Users\jkerssemakers\Dropbox\JK_Art_recent\2021_ArtDataBaseWebsite\';


switch sourcetype
    case 'Works', ImageSourcePath='C:\Users\jkerssemakers\Dropbox\JK_Art_recent\2021_ArtDataBaseWebsite\DataBase_Works\';
    case 'Examples', ImageSourcePath='C:\Users\jkerssemakers\Dropbox\JK_Art_recent\2021_ArtDataBaseWebsite\Examples\';

end


ImageOutPath='C:\Users\jkerssemakers\Dropbox\JK_Art_recent\Continuous\matlab_art_output\2021_Selected_Works\';
%if isdir(ImageOutPath), rmdir(ImageOutPath,'s');  end
mkdir(ImageOutPath);

%source database
sourcefile='Jacob KerssemakersArtDatabase.xlsx';


%identify headers
%% get deailed info for experiment
[numdat,txtdat]=xlsread(strcat(InPath,sourcefile));

 [catnumbers,catstrings]=xlsread(strcat(InPath,sourcefile));
  [~, ~,all_entries]=fetch_entries(catnumbers,catstrings);
 
%two options to get the names:
cur_code_pth=pwd; 
if strcmp(sourcetype, 'Examples')   %raw mode: read all in buffer dir    
    cd(ImageSourcePath);  %go to image directory
    names_struct=dir('*.*g');
    NameList=cell(length(names_struct),1);
    for nmi=1:length(names_struct)
        NameList{nmi,1}=names_struct(nmi).name;
    end
    cd(cur_code_pth);
else %use DB

 switch 1
    case 1, row_candidates=find(all_entries.Ranking>3); 
    case 2, row_candidates=find((strcmp(all_entries.Technique,'B/W Drawing')&(all_entries.Ranking>=3))); 
    case 5, row_candidates=find((strcmp(all_entries.Type,'panorama'))&(strcmp(Technique,'B/W Drawing')));             
    case 6, row_candidates=find((strcmp(all_entries.Type,'science'))); 
    case 7,  row_candidates=find((strcmp(all_entries.Type,'other'))&...
                  (strcmp(Place,'Academy/Course')));
    case 8,  row_candidates=find((strcmp(all_entries.Type,'Panorama'))&(strcmp(Technique,'Oil/Acrylic')));  
    case 9, row_candidates=find((strcmp(Place,'Scilly')));
    case 11,row_candidates=find(strcmp(all_entries.Type,'portrait/model')&(Ranking==0)); 
    case 12,row_candidates=find(strcmp(all_entries.Type,'postcard')&(all_entries.Ranking>60)); 
    case 13, row_candidates=find((strcmp(all_entries.Type,'quicknotes'))&strcmp(all_entries.Place,'Frankrijk'));  
    case 14, row_candidates=find((strcmp(Place,'Den Haag')));    
 end
   NameList=all_entries.FileNames(row_candidates);  
 
 
end
 
 entries=Collect_DB_props(NameList,all_entries);
 LC=length(NameList);
 
 
 for  idx=1:LC    
     disp(strcat('entry',num2str(idx),'of',num2str(LC)));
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

 
