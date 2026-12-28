function DB0252_Just_Resave_WorkSelection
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

ImageSourcePath='C:\Users\jkerssemakers\Dropbox\JK_Art_recent\Continuous\2038_ArtDataBaseWebsite\DataBase_Works\';
ImageOutPath='C:\Users\jkerssemakers\Dropbox\JK_Art_recent\Continuous\art_code_output\2026_Selected_Works\';


if isdir(ImageOutPath), rmdir(ImageOutPath,'s');  end
mkdir(ImageOutPath);

%source database
sourcefile='Jacob KerssemakersArtDatabase.xlsx';


%identify headers
[catnumbers,catstrings]=xlsread(strcat(InPath,sourcefile));
 [~, ~,all_entries]=fetch_entries(catnumbers,catstrings,'Book_All');
 
%two options to get the names:
cur_code_pth=pwd; 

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
    case 16, row_candidates=find((all_entries.Mains>=1) & strcmp(all_entries.Sold,'n')); 
    case 17, row_candidates=find((strcmp(all_entries.Type,'assembly')));
 end

 NameList=all_entries.FileNames(row_candidates);  
 
  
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
             
             if savit, imwrite(outim, outpathfilname, 'jpg','Quality',100);      
             end
         end
     end
     if write_cat, catline=Write_catalogue_line(idx,entries,idx);
                   disp(catline);
     else          disp(strcat(FileNameOut ,'_entry',num2str(idx),'of',num2str(LC)));
     end
 end


function catline=Write_catalogue_line(cat_index,entries,ImIdx);
     %build catalogue text line     
    width=num2str(entries.Length(ImIdx));
    height=num2str(entries.Height(ImIdx));
    tech=char(entries.Technique(ImIdx));
    price=num2str(entries.Price(ImIdx));
    FileName=char(entries.FileNames(ImIdx));
    %Date=char(entries.Date(ImIdx));
     catline=([num2str(cat_index), blanks(1) ,'"',FileName(12:end-4),'"',blanks(1), ...
             tech, ';',blanks(1), width, 'x',height,'cm', blanks(1),...
             '(',FileName(1:4),')',blanks(1)]);
          
function catline=Write_catalogue_line(cat_index,entries,ImIdx);
 %build catalogue text line     
width=num2str(entries.Length(ImIdx));
height=num2str(entries.Height(ImIdx));
tech=char(entries.Technique(ImIdx));
price=num2str(entries.Price(ImIdx));
FileName=char(entries.FileNames(ImIdx));
%Date=char(entries.Date(ImIdx));
 catline=([num2str(cat_index), blanks(1) ,'"',FileName(12:end-4),'"',blanks(1), ...
         tech, ';',blanks(1), width, 'x',height,'cm', blanks(1),...
         '(',FileName(1:4),')',blanks(1)]);


function DB_props=Collect_DB_props(names,all_entries);
%Add number of lanes to the multi-lane files
   % row_candidates=find(strcmp(all_entries.Lanes,'y'));
   fils=length(names);
   for ii=1:fils
        nme=names{ii};
        idx=find(strcmp(all_entries.FileNames,nme));
        DB_props.Subject(ii,1)=all_entries.Subject(idx);
        DB_props.Type(ii,1)=all_entries.Type(idx);
        DB_props.Place(ii,1)=all_entries.Place(idx);
        DB_props.Technique(ii,1)=all_entries.Technique(idx);
        DB_props.Material(ii,1)=all_entries.Material(idx);
        DB_props.FileNames(ii,1)=all_entries.FileNames(idx);
        DB_props.Ranking(ii,1)=all_entries.Ranking(idx);
        DB_props.Sold(ii,1)=all_entries.Sold(idx);
        DB_props.Owner(ii,1)=all_entries.Owner(idx);
        DB_props.lanes(ii,1)=all_entries.Lanes(idx);
        DB_props.Price(ii,1)=all_entries.Price(idx);
        DB_props.AspectRatio(ii,1)=all_entries.AspectRatio(idx);
        DB_props.When(ii,1)=all_entries.When(idx);
        DB_props.WhenSold(ii,1)=all_entries.WhenSold(idx);
        DB_props.Status(ii,1)=all_entries.Status(idx);
        DB_props.Length(ii,1)=all_entries.Length(idx);
        DB_props.Height(ii,1)=all_entries.Height(idx);
   end 