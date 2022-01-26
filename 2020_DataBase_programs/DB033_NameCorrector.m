function DB033_NameCorrector
%JWJK_A:-------------------------------------------------------------------
%batch rename works
%1) copy the full DB.xlsx, add a column NEW NAME and change fields at wish
%2) copy the art directory as safety buffer; check consistency
%3  perform renameing
%4 check DB and Dir consistency with new column
%5 if all okay, rename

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
Renamepath=[InPath 'DataBase_Works_RENAMES\'];
%source database
sourcefile='Jacob KerssemakersArtDatabase_RENAMES.xlsx';
formatOut = 'mmmm dd yyyy HH_MM_SS_AM';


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
col_currentname=find(strcmp(HeadersIN,'filename')); %identify type column 
col_newname=find(strcmp(HeadersIN,'NEW filename')); %identify type column 
CurrentFileNames=ValuesIN_text(:,col_currentname);
NewFileNames=ValuesIN_text(:,col_newname);
LF=length(NewFileNames);

clc;
renames=0;
for ii=1:LF
    curname=char(CurrentFileNames(ii));
    newname=char(NewFileNames(ii));
    if ~strcmp(curname,newname)
        renames=renames+1;
        disp([curname '-->' newname]);
        stillexist=((exist([Renamepath curname]))==2);
        if stillexist
            im=imread([Renamepath curname]);
            imwrite(im,[Renamepath  newname],'jpg');
            %imshow(im);
            pause(0.1);
            delete([Renamepath curname]);
        end
    end
end
disp(renames);
dum=1;





