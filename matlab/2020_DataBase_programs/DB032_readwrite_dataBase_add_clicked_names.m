function DB032_readwrite_dataBase_add_clicked_names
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
mainpath=swap_path('Dropbox\JK_Art_recent\Continuous\matlab_art_output\2021_Verhalen\Output\');
switch 9
    case 1, clickpath=[mainpath 'Book_Klad\Catalogue_Book_Klad_all_aboverank_3\'];
    case 2, clickpath=[mainpath 'Book_Klad\Catalogue_Book_Klad_nostory_and_cursus\'];
    case 3, clickpath=[mainpath 'Book_Klad\Catalogue_Book_Klad_ding_dier_curi_sci\'];
    case 4, clickpath=[mainpath 'Book_Klad\Catalogue_Book_Klad_madeJanuary_goodones_left\'];
    case 5, clickpath=[mainpath 'Book_All\Catalogue_Book_All_madeJanuary_24_2022_20_26\'];
    case 6, clickpath=[mainpath 'Book_All\Catalogue_Book_All_madeAugust_05_2022_13_26\'];
    case 7, clickpath=[mainpath 'Book_All\Catalogue_Book_All_madeJanuary_23_2023_21_39\'];
    case 8, clickpath=[mainpath 'Book_All\Catalogue_Book_All_madeJune_06_2023_18_30\'];
    case 9, clickpath=[mainpath 'Book_All\Catalogue_Book_All_madeJanuary_01_2024_17_15\'];
end
%source database
sourcefile='Jacob KerssemakersArtDatabase.xlsx';
formatOut = 'mmmm dd yyyy HH_MM_SS_AM';
targetalreadywritten=0;
if ~targetalreadywritten
    targetfile=strcat('Jacob KerssemakersArtDatabase_Target',datestr(now,formatOut),'.xlsx');
else
    targetfile='Jacob KerssemakersArtDatabase_TargetJanuary 13 2022 12_29_51_PM.xlsx';;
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
    Field_colidx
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
   load([bookpath 'clickresults.mat'], 'clicked_names','up_or_down_list','last_page');
   LC=length(clicked_names);   
   for ii=1:LC
       clickname=clicked_names(ii);
       N_clicked=length(find(strcmp(clickname,clicked_names)));
       idx=find(strcmp(clickname,FileNames));
       sel=find(strcmp(clickname,clicked_names));
       N_clicked=length(sel);
       if ~isempty(idx)
            clickscore=sum(up_or_down_list(sel));
            click_col(idx)=clickscore;
       end
   end
end








