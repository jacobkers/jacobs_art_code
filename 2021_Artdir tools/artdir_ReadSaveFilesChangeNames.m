function dum=artdir_ReadSaveFilesChangeNames
%This scripts reads and saves an alphabetic list of images just to make a specific order of dates

%Jacob, 5-3-2013/
%re-edit 2021
action.resave_renamed_files=1;
cur_code_pth=pwd;
cd ..
main_code_path=pwd;
addpath([main_code_path '\tools']);
cd(cur_code_pth);

close all;

%% set paths
%ImageSourcePath=swap_path('\Dropbox\JK_Art_archive\Art_Projects 2020 and before\Ezeltje\');
ImageSourcePath=swap_path('Dropbox\JK_Art_archive\Art_Objects 2020 and before\');
initval.outpath=swap_path('\Dropbox\JK_Art_recent\Continuous\matlab_art_output\2021_Artdir tools\');
ImageOutPathA=[initval.outpath '\GoodNames\'];
ImageOutPathB=[initval.outpath '\Names2change\'];
if ~isdir(ImageOutPathA), mkdir(ImageOutPathA); end
if ~isdir(ImageOutPathB), mkdir(ImageOutPathB); end


%% scroll directory tree
fullartlist=Scroll_ImageDirs(ImageSourcePath,'*.j*g');
fullartlist=adapt_by_exclusion_list(fullartlist,ImageSourcePath);


fullartfilenamelist=struct2cell(fullartlist);
artnamelist=fullartfilenamelist(2,:)';
[FF,~]=size(artnamelist);

dum=1;
cnt=0;
for ii=862:FF
    FileName=fullartlist(ii).filname;
    FullDirName=fullartlist(ii).dirname;
    ThisdirName=get_immediate_dir(FullDirName);
    disp([num2str(ii),':', FileName]);
    outim=imread(strcat(FullDirName,'\',FileName));
    
    %% collect some naming styles
     [file_name_date, file_name_text]=check_date_name(FileName);    
    [dir_date, dirtext]=check_date_name(ThisdirName);  
    improps=imfinfo(strcat(FullDirName,'\',FileName));
    file_attrib_date=datestr(datenum(improps.FileModDate,'dd-mmm-yyyy HH:MM:SS'),'yyyy_mm_dd');
    file_attrib_time=datestr(datenum(improps.FileModDate,'dd-mmm-yyyy HH:MM:SS'),'HHMM');
    
    %% choose date
    if ~isempty(file_name_date)
         out_date=file_name_date;
         out_text=file_name_text(1:end-4);
    else
        if ~isempty(dir_date)
            out_date=dir_date;
            out_text=[dirtext blanks(1) 'T' file_attrib_time];
        else
            out_date=file_attrib_date;
            out_text=['T' file_attrib_time blanks(1) file_name_text(1:end-4)];
        end     
    end    
    %disp(out_text)
    %% build name
    if isempty(file_name_date)  %bad filename
        %outname=[out_date blanks(1) 'T' file_attrib_time blanks(1) 'Ezeltje_' file_name_text];
        outname=[out_date blanks(1) ,out_text '.jpg'];  
    else  %good name
        outname=[FileName(1:end-4), '.jpg'];    
    end
    
    outname=clean_name(outname);
    disp([dirtext '\', FileName(1:end-4) '-->' outname]);
    %% finally, save the newly named files
    if action.resave_renamed_files
    target=strcat(ImageOutPathA,outname); 
          imwrite( outim, target,'jpg');
    end
end

function ThisDirName=get_immediate_dir(FullDirName);
sep_i=strfind(FullDirName,'\');
if sep_i(end)==length(FullDirName) %very end of dir name...
    pick_i=sep_i(end-1); 
else
     pick_i=sep_i(end);
end
if~isempty(sep_i)
    ThisDirName=FullDirName(pick_i(end)+1:end);  %last dir
else
    ThisDirName=FullDirName;
end
 

function [date_part, text_part]=check_date_name(Name);
    %check if ths dir name is regular notation
     %add year code if not full '1900_00_00';
       namestart=find(isletter(Name), 1 );
       if namestart==12  %correct
            date_part=Name(1:10);
            text_part=Name(12:end);
       else
            date_part=[];
            text_part=Name;
       end
       dum=1;
       
 
       
    