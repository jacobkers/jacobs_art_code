function A030_ReadWriteDataBase_AddCols
%JWJK_A:-------------------------------------------------------------------
%Click-ranking of database-categorized works
%
%Summary: his function reads my full art database and writes is as a dated
%copy with possibly some column additions or changes
%
%Input: images, excel database
%
%Output: command line: index&ranking, to be pasted to buffer excel
%
%References: %Jacob Kers 2017 %
%:JWJK_A-------------------------------------------------------------------


%------------------------------------------------------------------------
close all;
InPath='D:\jkerssemakers\My Documents\JK Art Recent\2016_11_16 WebsiteStuff\'
ImageSourcePath='D:\jkerssemakers\My Documents\JK Art Recent\2016_11_16 WebsiteStuff\DataBase_Works\'

%source database
sourcefile='Jacob KerssemakersArtDatabase.xlsx';
formatOut = 'mmmm dd yyyy HH_MM_SS_AM';
targetfile=strcat('Jacob KerssemakersArtDatabase_Target',datestr(now,formatOut),'.xlsx');

%% DATABASE IMAGES : pictures in database (optional)
if 0
fullartlist=Scroll_ImageDirs(ImageSourcePath,'*.j*g');
fullartfilenamelist=struct2cell(fullartlist);
artnamelist=(fullartfilenamelist(2,:))';
end

%% DATABASE LIST: identify headers
[numdat,txtdat]=xlsread(strcat(InPath,sourcefile));
%the 'numdat' rows are shifted one, column indexes are identical
%for re-writing, use first numdat row to detrmine text or numeric input
%(for text, numeric is empty)
HeadersIN=txtdat(1,:); 
ValuesIN_text=txtdat(2:end,:);
ValuesIN_num=numdat;
LH=length(HeadersIN);
IsItText=isnan(nanmax(ValuesIN_num));
 
 
%% somespecific column actions
col_index=find(strcmp(HeadersIN,'index')); %identify type column
col_type=find(strcmp(HeadersIN,'main/other')); %identify type column 
col_place=find(strcmp(HeadersIN,'place')); %identify type column
col_technique=find(strcmp(HeadersIN,'technique')); %identify type column
col_filename=find(strcmp(HeadersIN,'filename')); %identify type column
 
FileIndex=ValuesIN_num(1:end,col_index);
Type=ValuesIN_text(2:end,col_type);
Place=ValuesIN_text(2:end,col_place);
Technique=ValuesIN_text(2:end,col_technique);
FileName=ValuesIN_text(2:end,col_filename);


%'Advanced category search: row selection by header keyword 
if 0
    row_candidates=find((strcmp(Type,'Panorama'))&(strcmp(Technique,'Col.Drawing'))); 
    row_candidates=find((strcmp(Type,'postcard'))); 
    LC=length(row_candidates);
    [~,shuffle_idx]=sort(rand(1,LC));
    row_candidates=row_candidates(shuffle_idx);  %pick at random
end

%% image-by image loading for chosen category
if 0
 for  ii=1:LC
     idx=row_candidates(ii);
     disp(strcat('entry',num2str(ii),'of',num2str(LC)));
     outim=imread(strcat(ImageSourcePath,char(FileName(idx))));
     outim=Scale_it(outim,500,500);
     imshow(outim)
     pause(0.5);
     if 0         
         [rr,cc,~]=size(outim);
         [x,y,but]=ginput(1);
         Rank=x/cc*100;
         RankList(ii,:)=[FileIndex(idx) Rank];
         RankList(1:ii,:)
         dum=1;
     end     
 end
end

%%  example of direct acces of single values
 if 0
     Label='2014_11_13 Borneokade.jpg';
     Field='aspectratio';     
     Field_colidx=find(strcmp(HeadersIN,Field));
     Label_colidx=find(strcmp(HeadersIN,'filename'));  %index of column
     All_Labels=txtdat(2:end,Label_colidx);  %full column
     Label_rowidx=find(strcmp(Label,All_Labels)); 
     
     if IsItText(Field_colidx)
        artval=char(ValuesIN_text(Label_rowidx,Field_colidx));
     else
        artval=ValuesIN_num(Label_rowidx,Field_colidx);
     end
 end

HeadersOUT=[HeadersIN 'clickrank' 'fittoshow' ,'miscategorized'];
xlswrite(strcat(InPath,targetfile),HeadersOUT,'Sheet1','A1');

dum=1;


ColLetters='ABCDEFGHIJKLMNOPQRSTUVWXYZ';
if 1
for Field_colidx=1:LH
    Field_colidx
    if IsItText(Field_colidx)
        artval_col=(ValuesIN_text(:,Field_colidx));
     else
        artval_col=ValuesIN_num(:,Field_colidx);
    end
    if Field_colidx<27
        ColName=ColLetters(Field_colidx);
    else
        ColName=strcat('A',ColLetters(Field_colidx)); %next 26....
    end
    colname=strcat(ColName,'2');
    xlswrite(strcat(InPath,targetfile),artval_col,'Sheet1',colname);  
     dum=1;
end
end


%% write extra columns, processed from separate 'ranking' file
if 1 
    [RankingCol,Fit2ShowCol,MisCatCol]=Get_ClickRanking(InPath,ValuesIN_num);
    
    if (LH+1)<27, colname1=strcat(ColLetters(LH+1),'2');else 
                  colname1=strcat('A',ColLetters(LH-26+1),'2'); end
    if (LH+2)<27, colname2=strcat(ColLetters(LH+2),'2');else 
                  colname2=strcat('A',ColLetters(LH-26+2),'2'); end
    if (LH+3)<27, colname3=strcat(ColLetters(LH+3),'2');else 
                  colname3=strcat('A',ColLetters(LH-26+3),'2'); end    
        
    xlswrite(strcat(InPath,targetfile),RankingCol,'Sheet1',colname1);
    xlswrite(strcat(InPath,targetfile),Fit2ShowCol,'Sheet1',colname2);
    xlswrite(strcat(InPath,targetfile),MisCatCol,'Sheet1',colname3);
end

function [RankingCol,Fit2ShowCol,MisCatCol]=Get_ClickRanking(InPath,ValuesIN_num);
%JWJK_C:
%read a click-ranked table of file index and rank; build a column from
%these. empty elements are left at 0
%:JWJK_C
[Ranked,~]=xlsread(strcat(InPath,'Ranking By Type.xlsx'));
[Rd,~]=size(Ranked);
[Ra,~]=size(ValuesIN_num);
Indices=ValuesIN_num(:,1);
RankingCol=zeros(Ra,1);
Fit2ShowCol=zeros(Ra,1);
MisCatCol=zeros(Ra,1);
for ii=1:Rd
    FileIndex=Ranked(ii,1);
    RankingCol(FileIndex==Indices)=Ranked(ii,2);   
    Fit2ShowCol(FileIndex==Indices)=1.0*(Ranked(ii,3)>50);
    MisCatCol(FileIndex==Indices)=Ranked(ii,4);  
end
dum=1;







