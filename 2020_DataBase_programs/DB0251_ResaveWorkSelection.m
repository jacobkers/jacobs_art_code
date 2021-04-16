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
InPath='C:\Users\jkerssemakers\Dropbox\JK Art_recent\2021_ArtDataBaseWebsite\'
ImageSourcePath='C:\Users\jkerssemakers\Dropbox\JK Art_recent\2021_ArtDataBaseWebsite\DataBase_Works\'
ImageOutPath='C:\Users\jkerssemakers\Dropbox\JK Art_recent\2021_Selected_Works\';
if isdir(ImageOutPath), rmdir(ImageOutPath,'s');  end
mkdir(ImageOutPath);

%source database
sourcefile='Jacob KerssemakersArtDatabase.xlsx';


%pictures in database
fullartlist=Scroll_ImageDirs(ImageSourcePath,'*.j*g');
fullartfilenamelist=struct2cell(fullartlist);
artnamelist=(fullartfilenamelist(2,:))';

%identify headers
%% get deailed info for experiment
[numdat,txtdat]=xlsread(strcat(InPath,sourcefile));

 Headers=txtdat(1,:);
 col_index=find(strcmp(Headers,'index')); %identify type column
 col_type=find(strcmp(Headers,'main/other')); %identify type column 
 col_place=find(strcmp(Headers,'place')); %identify type column
 col_technique=find(strcmp(Headers,'technique')); %identify type column
 col_filename=find(strcmp(Headers,'filename')); %identify type column
 col_ranked=find(strcmp(Headers,'ranking')); %identify type column
 
 
 FileIndex=numdat(1:end,col_index);
 Type=txtdat(2:end,col_type);
 Place=txtdat(2:end,col_place);
 Technique=txtdat(2:end,col_technique);
 FileName=txtdat(2:end,col_filename);
 Ranking=numdat(1:end,col_ranked);
 
 switch 14
    case 1,row_candidates=find((strcmp(Type,'Panorama'))&(strcmp(Technique,'Col.Drawing'))); 
    case 2,row_candidates=find((strcmp(Type,'other'))&(strcmp(Place,'Katwijk'))); 
    case 3,row_candidates=find((strcmp(Type,'portrait/model'))); 
    case 4,row_candidates=find((strcmp(Type,'animal'))&(Ranking==0));
    case 5, row_candidates=find((strcmp(Type,'panorama'))&(strcmp(Technique,'Col.Drawing')));  
    case 6, row_candidates=find((strcmp(Type,'science'))); 
    case 7,  row_candidates=find((strcmp(Type,'other'))&...
                  (strcmp(Place,'Academy/Course')));
    case 8,  row_candidates=find((strcmp(Type,'Panorama'))&(strcmp(Technique,'Oil/Acrylic')));  
    case 9, row_candidates=find((strcmp(Place,'Scilly')));
    case 10,row_candidates=find((strcmp(Place,'Jacob'))&(Ranking==0));
    case 11,row_candidates=find(strcmp(Type,'portrait/model')&(Ranking==0)); 
    case 12,row_candidates=find(strcmp(Type,'postcard')&(Ranking>60)); 
    case 13, row_candidates=find((strcmp(Type,'quicknotes'))&strcmp(Place,'Frankrijk'));  
     case 14, row_candidates=find((strcmp(Place,'Den Haag')));
 end
 LC=length(row_candidates);
 if 1
    [~,shuffle_idx]=sort(rand(1,LC));
    row_candidates=row_candidates(shuffle_idx);  %pick at random
 end

 for  ii=1:LC
     idx=row_candidates(ii);
     disp(strcat('entry',num2str(ii),'of',num2str(LC)));
     outim=imread(strcat(ImageSourcePath,char(FileName(idx))));
     if shoit
         imshow(outim);
         pause(0.2);   
         title(FileName(idx))
     end
     FileNameOut=char(FileName(idx));
     outname=strcat(ImageOutPath,FileNameOut);
     disp(FileNameOut);  
     if savit
        imwrite(outim, outname, 'jpg','Quality',100);      
     end
 end
dum=1;

 
