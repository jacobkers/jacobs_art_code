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
InPath=swap_path('Dropbox\JK_Art_recent\2021_ArtDataBaseWebsite\');
bookoutpath=swap_path('Dropbox\JK_Art_recent\Continuous\matlab_art_output\2021_Verhalen\Output\');
clickpath=[bookoutpath 'Book_Klad\Catalogue_Book_Klad_madeJanuary_11_2022_23_20\'];

%source database
sourcefile='Jacob KerssemakersArtDatabase.xlsx';
formatOut = 'mmmm dd yyyy HH_MM_SS_AM';
targetalreadywritten=0;
if ~targetalreadywritten
    targetfile=strcat('Jacob KerssemakersArtDatabase_Target',datestr(now,formatOut),'.xlsx');
else
    targetfile='Jacob KerssemakersArtDatabase_TargetJanuary 12 2022 10_58_25_AM.xlsx';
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
 
 
%% column actions
col_filename=find(strcmp(HeadersIN,'filename')); %identify type column 
FileNames=ValuesIN_text(:,col_filename);

HeadersOUT=[HeadersIN 'clicked'];
xlswrite(strcat(InPath,targetfile),HeadersOUT,'Sheet1','A1');

ColLetters='ABCDEFGHIJKLMNOPQRSTUVWXYZ';

%% write the existing data to the target
if ~targetalreadywritten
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

%% write extra columns, processed from separate 'ranking' file
if 1 
    clicked_col=Get_ClickList(clickpath,FileNames);    
    if (LH+1)<27, colname1=strcat(ColLetters(LH+1),'2');else 
                  colname1=strcat('A',ColLetters(LH-26+1),'2'); end        
    xlswrite(strcat(InPath,targetfile),clicked_col,'Sheet1',colname1);
end

function click_col=Get_ClickList(bookpath,FileNames);
%JWJK_C:
%read a clicked namelist ; build a column from
%these. empty elements are left at 0
%Note that re-ranking overrrules earlier occurences of same entry
%:JWJK_C
LF=length(FileNames);
click_col=zeros(LF,1);
exist_clicked_data=(exist([bookpath 'clickresults.mat'])==2);
if exist_clicked_data
   load([bookpath 'clickresults.mat'], 'clicked_names','last_page');
   LC=length(clicked_names);   
   for ii=1:LC
       clickname=clicked_names(ii);
       idx=find(strcmp(clickname,FileNames));
       click_col(idx)=1;
   end
end








