function A025_Rankworks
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
close all;
InPath='D:\jkerssemakers\My Documents\JK Art Recent\2016_11_16 WebsiteStuff\'
ImageSourcePath='D:\jkerssemakers\My Documents\JK Art Recent\2016_11_16 WebsiteStuff\DataBase_Works\'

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
 col_year=find(strcmp(Headers,'year')); %identify type column
 
 
 FileIndex=numdat(1:end,col_index);
 Type=txtdat(2:end,col_type);
 Place=txtdat(2:end,col_place);
 Technique=txtdat(2:end,col_technique);
 FileName=txtdat(2:end,col_filename);
 Ranking=numdat(1:end,col_ranked);
 Year=numdat(1:end,col_year);
 
 switch 16
    case 1,row_candidates=find((strcmp(Type,'Panorama'))&(strcmp(Technique,'Col.Drawing'))); 
    case 2,row_candidates=find((strcmp(Type,'other'))&(strcmp(Place,'Katwijk'))); 
    case 3,row_candidates=find((strcmp(Type,'portrait/model'))); 
    case 4,row_candidates=find((strcmp(Type,'animal'))&(Ranking==0));
    case 5, row_candidates=find((strcmp(Type,'panorama'))&(strcmp(Technique,'Col.Drawing')));  
    case 6, row_candidates=find((strcmp(Place,'Dana'))); 
    case 7,  row_candidates=find((strcmp(Type,'other'))&...
                  (strcmp(Place,'Academy/Course')));
    case 8,  row_candidates=find((strcmp(Type,'Panorama'))&(strcmp(Technique,'Oil/Acrylic')));  
    case 9, row_candidates=find((strcmp(Place,'Dana')));
    case 10,row_candidates=find((strcmp(Place,'Jacob'))&(Ranking==0));
    case 11,row_candidates=find(strcmp(Type,'antropomorphic')&(Ranking==0)); 
    case 12,row_candidates=find(strcmp(Type,'postcard')&(Ranking==0)); 
    case 13,row_candidates=find((strcmp(Place,'Academy/Course'))&(Ranking==0));
    case 14,row_candidates=find(strcmp(Type,'objects')&(Ranking==0)&(Year>=2007));
    case 15,row_candidates=find(strcmp(Type,'panorama')&(Ranking<=60));  %re-ranks
    case 16,row_candidates=find(strcmp(Type,'country')&(Ranking==0));
 end
 LC=length(row_candidates);
 [~,shuffle_idx]=sort(rand(1,LC));
 row_candidates=row_candidates(shuffle_idx);  %pick at random
 RankList=zeros(LC,5);
 for  ii=1:LC
     idx=row_candidates(ii);
     disp(strcat('entry',num2str(ii),'of',num2str(LC)));
     outim=imread(strcat(ImageSourcePath,char(FileName(idx))));
     outim=Scale_it(outim,800,500);
     imshow(outim)
     title(FileName(idx))
     
     pause(0.2);
     if clickit   
         tic;
         [rr,cc,~]=size(outim);
         hold on;
         text(-20,-10,'fit, ugly..', 'BackgroundColor','w');
         text(cc+5,rr+10,'unfit, nice', 'BackgroundColor','w');
         text(-20,rr+10,'unfit, ugly', 'BackgroundColor','w');
         text(cc+5,-20,'fit, nice!!','FontWeight','bold', 'BackgroundColor','w');
         text(cc/2-25,rr+20,'rightclick if wrong category', 'BackgroundColor','w')
         plot([1 cc],[rr/2 rr/2],'r-');
         plot([cc/2 cc/2],[1 rr],'r-');
         [x,y,but]=ginput(1);
         Rank=round(x/cc*100);
         Fitness=round((rr-y)/rr*100);
         Miscat=1.0*(but==3);
         T_judge = round(toc);
         RankList(ii,:)=[FileIndex(idx) Rank Fitness Miscat T_judge];
         RankList(1:ii,:)
         hold off;
     end     
 end
dum=1;

 
