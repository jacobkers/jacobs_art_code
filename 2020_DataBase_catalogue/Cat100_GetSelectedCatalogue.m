function [Headers,catnumbers_out,catstrings_out,row_candidates,entries]=Cat100_GetSelectedCatalogue(initval)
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
%------------------------------------------------------------------------
shoit=0;
close all;

%source database
sourcefile='Jacob KerssemakersArtDatabase.xlsx';

%pictures in database
fullartlist=Scroll_ImageDirs(initval.ImageSourcePath,'*.j*g');
fullartfilenamelist=struct2cell(fullartlist);
artnamelist=(fullartfilenamelist(2,:))';

%identify headers
%% get detailed info 
[catnumbers,catstrings]=xlsread(strcat(initval.excel_databasepath,sourcefile));
[Headers, ~,entries]=fetch_entries(catnumbers,catstrings);
 
 switch initval.buildcatno
    case 2,
        row_candidates=find(...
            (strcmp(entries.Type,'seaside')) &...
            (strcmp(entries.Place,'Katwijk'))); 
    case 3,
        row_candidates=find(strcmp(entries.Owner,'PM'));
    case 4, %Sales, optionally sorted by year out
        row_candidates=find(strcmp(entries.Sold,'y'));
            sortcol=entries.YearOut(row_candidates);
            [~,idxes]=sort(sortcol);
            row_candidates=row_candidates(idxes);
    case 5, %Panorama's
        row_candidates=find(strcmp(entries.Type,'panorama'));
    case 6, %Kunsthal
        row_candidates=find(strcmp(entries.Where,'KunstHal'));
        sortcol=entries.Lanes(row_candidates);
         [vals,idxes]=sort(sortcol,'descend');
         row_candidates=row_candidates(idxes);
     case 7, %Animals
        row_candidates=find(strcmp(entries.Type,'animal'));
     case 8, %Animals
        row_candidates=find(strcmp(entries.Type,'antropomorphic'));
    case 9, %Science
        row_candidates=find(strcmp(entries.Type,'science'));
     case 10, %public, on website
        row_candidates=find(strcmp(entries.Public,'y'));
     case 11, %all
        row_candidates=find(~strcmp(entries.Technique,'Introduction'));
      case 11.1, %all_screen1
        row_candidates=find(~strcmp(entries.Technique,'Introduction')&...
                                   (entries.Ranking>3));
     case 12, %expoWeesp
         col_ExpoWeesp=find(strcmp(Headers,'expo_Weesp2019')); %identify type column
         ExpoWeesp19=catnumbers(1:end,col_ExpoWeesp);
         row_candidates=find(ExpoWeesp19==1);
      case 13, %expoKatwijk
         col_ExpoBiebsGravezande=find(strcmp(Headers,'Bieb sGravezande')); %identify type column
         ExpoExpoBiebsGravezande=catnumbers(1:end,col_ExpoBiebsGravezande);
         row_candidates=find(ExpoExpoBiebsGravezande==1);
      case 14, %this year
         row_candidates=find((entries.Year==2020)&...
                             (~strcmp(entries.Technique,'Introduction')));
      case 15, %Zutphen
         row_candidates=find(strcmp(entries.Place,'Zutphen'));
      case 16, %LingePoli
         col_LingePoli=find(strcmp(Headers,'LingePoli')); %identify type column
         Expo_LingePoli=catnumbers(1:end,col_LingePoli);
         row_candidates=find(Expo_LingePoli>=1);
         sortcol=Expo_LingePoli(row_candidates);
         [vals,idxes]=sort(sortcol,'ascend');
         row_candidates=row_candidates(idxes);
     case 17 %Katwijk
         row_candidates=find(strcmp(entries.Place,'Katwijk'));
%           sortcol=Lanes(row_candidates);
%          [vals,idxes]=sort(sortcol,'descend');
%          row_candidates=row_candidates(idxes);
 case 18 %Beatrix
         col_Beatrix=find(strcmp(Headers,'Beatrix')); %identify type column
         Expo_Beatrix=catnumbers(1:end,col_Beatrix);
         row_candidates=find(Expo_Beatrix>=1);
         sortcol=entries.Lanes(row_candidates); [vals,idxes]=sort(sortcol,'descend');
         row_candidates=row_candidates(idxes);
  case 19 %Kenia
         row_candidates=find((strcmp(entries.Place,'Kenia')&strcmp(entries.Sold,'y')));
  case 20 %Bolwerck
         col_Bolwerck=find(strcmp(Headers,'Bolwerck')); %identify type column
         Expo_Bolwerck=catnumbers(1:end,col_Bolwerck);
         row_candidates=find(Expo_Bolwerck>=1);
         sortcol=entries.Height(row_candidates); [vals,idxes]=sort(sortcol,'descend');
         row_candidates=row_candidates(idxes);
 end
 
 LC=length(row_candidates);
 
 catnumbers_out=catnumbers(row_candidates,:);
 catstrings_out=[Headers; catstrings(row_candidates+1,:)];
 [~, ~,entries]=fetch_entries(catnumbers_out,catstrings_out);
dum=1;
 
