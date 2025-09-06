function DB030_ReadWriteDataBase_AddCols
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
close all;
InPath=swap_path('Dropbox\JK_Art_recent\Continuous\2038_ArtDataBaseWebsite\');
ImageSourcePath=swap_path('Dropbox\JK_Art_recent\Continuous\2038_ArtDataBaseWebsite\DataBase_Works\');

%source database
sourcefile='Jacob KerssemakersArtDatabase.xlsx';
formatOut = 'mmmm dd yyyy HH_MM_SS_AM';
targetfile=strcat('Jacob KerssemakersArtDatabase_Target',datestr(now,formatOut),'.xlsx');

runtype='add_ranking';
runtype='add_imageprops';


%% DATABASE IMAGES : pictures in database (optional)
if 0
fullartlist=Scroll_ImageDirs(ImageSourcePath,'*.j*g');
fullartfilenamelist=struct2cell(fullartlist);
artnamelist=(fullartfilenamelist(2,:))';
end

%% DATABASE LIST: identify headers
[numdat,txtdat]=xlsread(strcat(InPath,sourcefile));
%the 'numdat' rows are shifted one, column indexes are identical
%for re-writing, use first numdat row to determine text or numeric input
%(for text, numeric is empty)

HeadersIN=txtdat(1,:); 

%crop for testing
N_max=100000;
[N_art,~]=size(numdat);
cropit=min([N_art,N_max]);

ValuesIN_text=txtdat(2:cropit+1,:);
ValuesIN_num=numdat(1:cropit,:);

LH=length(HeadersIN);
IsItText=isnan(nanmax(ValuesIN_num));
 
 
%% somespecific column actions
col_index=find(strcmp(HeadersIN,'index')); %identify type column
col_type=find(strcmp(HeadersIN,'main/other')); %identify type column 
col_place=find(strcmp(HeadersIN,'place')); %identify type column
col_technique=find(strcmp(HeadersIN,'technique')); %identify type column
col_filename=find(strcmp(HeadersIN,'filename')); %identify type column
col_length=find(strcmp(HeadersIN,'length')); %identify type column

FileIndex=ValuesIN_num(1:end,col_index);
Type=ValuesIN_text(1:end,col_type);
Place=ValuesIN_text(1:end,col_place);
Technique=ValuesIN_text(1:end,col_technique);
FileName=ValuesIN_text(1:end,col_filename);
Length_cm=ValuesIN_num(1:end,col_length);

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
     if 0   %here, click to judge it. The better the painting, the more to the right,       
         [rr,cc,~]=size(outim);
         [x,y,but]=ginput(1);
         Rank=x/cc*100;
         RankList(ii,:)=[FileIndex(idx) Rank];
         RankList(1:ii,:)
         dum=1;
     end     
 end
end

%% image-by image loading, get RGB and other props
if strcmp(runtype,'add_imageprops')

 LC = length(FileName);
 %Red Green Blue StdRed, StdGreen, StdBlue 
 Improps=zeros(LC,7);
 for  ii=1:LC
     disp(strcat('entry',num2str(ii),'of',num2str(LC)));
     outim=imread(strcat(ImageSourcePath,char(FileName(ii))));
     
     %imshow(outim)
     %pause(0.5);       
     [rr,cc,dd]=size(outim);
     L_painting=Length_cm(ii);
     pix_per_mm=cc/(L_painting*10);
     if dd==3
         Red=double(outim(:,:,1));
         Green=double(outim(:,:,2));
         Blue=double(outim(:,:,3));
         Gray=(Red+Green+Blue)/3;
         RGB=round([mean(Red(:)), mean(Green(:)), mean(Blue(:))]);
         stRGB=round([std(Red(:)), std(Green(:)), std(Blue(:))]);
     end
     if dd==1  %B/W
         Gray=double(outim);
         RGB=round([mean(Gray(:)), mean(Gray(:)), mean(Gray(:))]);
         stRGB=round([std(Gray(:)), std(Gray(:)), std(Gray(:))]);
     end
     Toets_pix=Estimate_toets(Gray);
     Toets_mm=Toets_pix/pix_per_mm;
     Improps(ii,:)=[RGB stRGB Toets_mm];       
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
        ColName=strcat('A',ColLetters(Field_colidx-26)); %next 26....
    end
    colname=strcat(ColName,'2');
    xlswrite(strcat(InPath,targetfile),artval_col,'Sheet1',colname);  
     dum=1;
end
end

%% write headers and extra columns, rankings
if strcmp(runtype, 'add_ranking')   
    HeadersOUT=[HeadersIN 'clickrank' 'fittoshow' ,'miscategorized'];
    xlswrite(strcat(InPath,targetfile),HeadersOUT,'Sheet1','A1');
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


%% write extra columns, processed from imageprops
if  strcmp(runtype,'add_imageprops');
    extras=[{'Reds'}, {'Greens'} ,{'Blues'}, {'std_Reds'}, {'std_Greens'} ,{'std_Blues'},{'toets_mm'}];
    HeadersOUT=[HeadersIN extras];
    xlswrite(strcat(InPath,targetfile),HeadersOUT,'Sheet1','A1');
    for ci=1:length(extras)
        if (LH+ci)<27, colname1=strcat(ColLetters(LH+1),'2');else 
                      colname1=strcat('A',ColLetters(LH-26+ci),'2'); end
        xlswrite(strcat(InPath,targetfile),Improps(:,ci),'Sheet1',colname1);
    end
end

function Toets=Estimate_toets(Gray)
%estimate the density of edge crossings
resolution=5; %to handle smoothing factor
Gray_ar=Gray(:);
L_ar=length(Gray_ar);
G_m=mean(Gray_ar);
sel1=find((Gray_ar(1:end-resolution)>G_m) & (Gray_ar(resolution:end-1)<G_m));
sel2=find((Gray_ar(1:end-resolution)<G_m) & (Gray_ar(resolution:end-1)>G_m));
Toets=round(L_ar/(length(sel1)+length(sel2)));
dum=1;

function [RankingCol,Fit2ShowCol,MisCatCol]=Get_ClickRanking(InPath,ValuesIN_num);
%JWJK_C:
%read a click-ranked table of file index and rank; build a column from
%these. empty elements are left at 0
%Note that re-ranking overrrules earlier occurences of same entry
%:JWJK_C
[Ranked,~]=xlsread(strcat(InPath,'Ranking By Type.xlsx'));
[Rd,~]=size(Ranked);
[Ra,~]=size(ValuesIN_num);
Indices=ValuesIN_num(:,1);
RankingCol=zeros(Ra,1);
Fit2ShowCol=zeros(Ra,1);
MisCatCol=zeros(Ra,1);
for ii=1:Rd  
    FileIndex=Ranked(ii,2);
    RankingCol(FileIndex==Indices)=Ranked(ii,3);   
    Fit2ShowCol(FileIndex==Indices)=1.0*(Ranked(ii,4)>50);
    MisCatCol(FileIndex==Indices)=Ranked(ii,5);  
end
dum=1;







