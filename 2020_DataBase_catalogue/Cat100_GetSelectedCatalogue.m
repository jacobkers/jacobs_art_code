function [Headers,catnumbers_out,catstrings_out]=Cat100_GetSelectedCatalogue(catalogue)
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
shoit=0;
if nargin<1
    catalogue=3;
    shoit=1;
end

close all;
InPath=swap_path('Dropbox\JK Art_recent\2021_ArtDataBaseWebsite\');
ImageSourcePath=swap_path('Dropbox\JK Art_recent\2021_ArtDataBaseWebsite\DataBase_Works\');

%source database
sourcefile='Jacob KerssemakersArtDatabase.xlsx';

%pictures in database
fullartlist=Scroll_ImageDirs(ImageSourcePath,'*.j*g');
fullartfilenamelist=struct2cell(fullartlist);
artnamelist=(fullartfilenamelist(2,:))';

%identify headers
%% get detailed info 
[catnumbers,catstrings]=xlsread(strcat(InPath,sourcefile));

 Headers=catstrings(1,:);
 col_index=find(strcmp(Headers,'index')); %identify type column
 col_type=find(strcmp(Headers,'main/other')); %identify type column 
 col_place=find(strcmp(Headers,'place')); %identify type column
 col_technique=find(strcmp(Headers,'technique')); %identify type column
 col_filename=find(strcmp(Headers,'filename')); %identify type column
 col_ranked=find(strcmp(Headers,'ranking')); %identify type column
 col_out=find(strcmp(Headers,'year out')); %identify type column
 col_sold=find(strcmp(Headers,'sold')); %identify type column
 col_owner=find(strcmp(Headers,'owner')); %identify type column
 col_show=find(strcmp(Headers,'show')); %identify type column
 col_where=find(strcmp(Headers,'where')); %identify type column
 col_lanes=find(strcmp(Headers,'lanes')); %identify type column
 col_year=find(strcmp(Headers,'year')); %identify type column
 
 
%Define some columns for selection
 FileIndex=catnumbers(1:end,col_index);
 Type=catstrings(2:end,col_type);
 Place=catstrings(2:end,col_place);
 Technique=catstrings(2:end,col_technique);
 FileName=catstrings(2:end,col_filename);
 Ranking=catnumbers(1:end,col_ranked);
 Sold=catstrings(2:end,col_sold);
 YearOut=catnumbers(1:end,col_out);
 Year=catnumbers(1:end,col_year);
 Owner=catstrings(2:end,col_owner);
 Where=catstrings(2:end,col_where);
 Public=catstrings(2:end,col_show);
 Lanes=catnumbers(1:end,col_lanes);

 
 
 switch catalogue
    case 2,
        row_candidates=find(...
            (strcmp(Type,'seaside')) &...
            (strcmp(Place,'Katwijk'))); 
    case 3,
        row_candidates=find(strcmp(Owner,'PM'));
    case 4, %Sales, optionally sorted by year out
        row_candidates=find(strcmp(Sold,'y'));
        if 1
            sortcol=YearOut(row_candidates);
            [~,idxes]=sort(sortcol);
            row_candidates=row_candidates(idxes);
        end
    case 5, %Panorama's
        row_candidates=find(strcmp(Type,'panorama'));
    case 6, %Kunsthal
        row_candidates=find(strcmp(Where,'KunstHal'));
        sortcol=Lanes(row_candidates);
         [vals,idxes]=sort(sortcol,'descend');
         row_candidates=row_candidates(idxes);
     case 7, %Animals
        row_candidates=find(strcmp(Type,'animal'));
     case 8, %Animals
        row_candidates=find(strcmp(Type,'antropomorphic'));
    case 9, %Science
        row_candidates=find(strcmp(Type,'science'));
     case 10, %public, on website
        row_candidates=find(strcmp(Public,'y'));
     case 11, %all
        row_candidates=find(~strcmp(Technique,'Introduction'));
     case 12, %expoWeesp
         col_ExpoWeesp=find(strcmp(Headers,'expo_Weesp2019')); %identify type column
         ExpoWeesp19=catnumbers(1:end,col_ExpoWeesp);
         row_candidates=find(ExpoWeesp19==1);
      case 13, %expoKatwijk
         col_ExpoBiebsGravezande=find(strcmp(Headers,'Bieb sGravezande')); %identify type column
         ExpoExpoBiebsGravezande=catnumbers(1:end,col_ExpoBiebsGravezande);
         row_candidates=find(ExpoExpoBiebsGravezande==1);
      case 14, %this year
         row_candidates=find((Year==2020)&...
                             (~strcmp(Technique,'Introduction')));
      case 15, %Zutphen
         row_candidates=find(strcmp(Place,'Zutphen'));
      case 16, %LingePoli
         col_LingePoli=find(strcmp(Headers,'LingePoli')); %identify type column
         Expo_LingePoli=catnumbers(1:end,col_LingePoli);
         row_candidates=find(Expo_LingePoli>=1);
         sortcol=Expo_LingePoli(row_candidates);
         [vals,idxes]=sort(sortcol,'ascend');
         row_candidates=row_candidates(idxes);
     case 17 %Katwijk
         row_candidates=find(strcmp(Place,'Katwijk'));
%           sortcol=Lanes(row_candidates);
%          [vals,idxes]=sort(sortcol,'descend');
%          row_candidates=row_candidates(idxes);
 case 18 %Kunsthal
         col_Beatrix=find(strcmp(Headers,'Beatrix')); %identify type column
         Expo_Beatrix=catnumbers(1:end,col_Beatrix);
         row_candidates=find(Expo_Beatrix>=1);
         sortcol=Expo_Beatrix(row_candidates); [vals,idxes]=sort(sortcol,'ascend');
         sortcol=Lanes(row_candidates); [vals,idxes]=sort(sortcol,'descend');
         row_candidates=row_candidates(idxes);
  case 19 %Kenia
         row_candidates=find((strcmp(Place,'Kenia')&strcmp(Sold,'y')));
 end
 
 LC=length(row_candidates);
 


 if shoit
     for  ii=1:LC
         idx=row_candidates(ii);
         disp(strcat('entry',num2str(ii),'of',num2str(LC)));
         outim=imread(strcat(ImageSourcePath,char(FileName(idx))));     
         imshow(outim);
         pause(0.2);   
         title(FileName(idx))
     end
 end
 
 catnumbers_out=catnumbers(row_candidates,:);
 catstrings_out=catstrings(row_candidates+1,:);
dum=1;

 
