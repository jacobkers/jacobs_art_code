function DB025_Rankworks
%JWJK_A:-------------------------------------------------------------------
%Click-ranking of works
%
%Summary: his function reads my full art database; loads an image from one year; finds the
%corresponding row; perform a ranking action; write ranking results to
%command line
%
%Approach: rank by cursor: leftmost in picture=0 (bad); right most  is 100
%(good)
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

clickit=1;
save_excel=1;
close all;
InPath='C:\Users\jkerssemakers\Dropbox\JK_Art_recent\2021_ArtDataBaseWebsite\';
ImageSourcePath='C:\Users\jkerssemakers\Dropbox\JK_Art_recent\2021_ArtDataBaseWebsite\DataBase_Works\';
sourcefile='Jacob KerssemakersArtDatabase.xlsx';  %source database

OutPath=swap_path('\Dropbox\JK_Art_recent\Continuous\matlab_art_output\2021_Ranking\');

if ~isdir(OutPath), mkdir(OutPath); end

%pictures in database
fullartlist=Scroll_ImageDirs(ImageSourcePath,'*.j*g');
fullartfilenamelist=struct2cell(fullartlist);
artnamelist=(fullartfilenamelist(2,:))';

%identify headers
%% get detailed info for experiment
 switch 2
        case 1  %first tim: load from DB ; (erases earlier results!)
%         [catnumbers,catstrings]=xlsread(strcat(InPath,sourcefile));
%         [~, ~,entries]=fetch_entries(catnumbers,catstrings);
%         
%           out_names=entries.FileNames;  %full-length list
%           out_ranking=entries.Ranking;
%           out_types=entries.Type;
     case 2
        load([OutPath 'current_rankings.mat'], 'out_ranking', 'out_names', 'out_types');
 end
 
switch 1
 case 1,row_candidates=find(out_ranking==2.5); 
end
 
 LC=length(row_candidates);
 [~,shuffle_idx]=sort(rand(1,LC));
 row_candidates=row_candidates(shuffle_idx);  %pick at random 
 
 clickbar=[1 2 3 4];
 clickmap=repmat(clickbar,5,1);
 figure(1);  subplot(2,1,2);
 pcolor(clickmap); shading flat;
 but=1;
 for  ii=1:LC
     if but==1
     file_idx=row_candidates(ii);
     file_name=out_names(file_idx);
     disp(strcat('entry',num2str(ii),'of',num2str(LC)));
     
     outim=imread(strcat(ImageSourcePath,char(out_names(file_idx))));
     outim=Scale_it(outim,800,500);
     
     figure(1); subplot(2,1,1);
     imshow(outim);
     title(Replace_underscores(char(out_names(file_idx)))); 
     pause(0.001);
    % close(gcf);
     if clickit   
         figure(1); subplot(2,1,2);
         %pcolor(clickmap), shading flat;
         [x,y,but]=ginput(1);
         NewRank=round(x);  %click blocks        
         out_ranking(file_idx)=NewRank;
         %text(NewRank,3, num2str(NewRank));
         disp([char(out_names(file_idx)) ':' num2str(NewRank)]);
         pause(0.5);
     end 
     if ((mod(ii,5)==0) | (ii>LC-6))
         save([OutPath 'current_rankings.mat'], 'out_ranking', 'out_names', 'out_types');
         [histrank, histax]=hist(out_ranking);
         figure(2); bar(histax,histrank);
     end
     end
 end
 
 if save_excel
     hdrs=[{'name'},{'type'},{'ranking'}];
     xlswrite([OutPath 'current_rankings.xlsx'],hdrs,'Sheet1','A1');
     xlswrite([OutPath 'current_rankings.xlsx'],out_names,'Sheet1','A2');
     xlswrite([OutPath 'current_rankings.xlsx'],out_types,'Sheet1','B2');
     xlswrite([OutPath 'current_rankings.xlsx'],out_ranking,'Sheet1','C2');
 end
dum=1;

 
