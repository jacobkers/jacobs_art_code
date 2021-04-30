function dum=artdir_ReadSaveFilesChangeNames
%This scripts reads and saves an alphabetic list of images just to make a specific order of dates

%Jacob, 5-3-2013/
%re-edit 2021

cur_code_pth=pwd;
cd ..
main_code_path=pwd;
addpath([main_code_path '\tools']);
cd(cur_code_pth);

close all;

%% set paths
ImageSourcePath=swap_path('\Dropbox\JK_Art_archive\Art_Projects 2020 and before\Ezeltje\');
ImageSourcePath=swap_path('Dropbox\JK_Art_archive\Art_Objects 2020 and before\');
initval.outpath=swap_path('\Dropbox\JK_Art_recent\Continuous\matlab_art_output\artdir_ReadSaveFilesChangeNames\');
ImageOutPathA=[initval.outpath '\GoodNames\'];
ImageOutPathB=[initval.outpath '\Names2change\'];
if ~isdir(ImageOutPathA), mkdir(ImageOutPathA); end
if ~isdir(ImageOutPathB), mkdir(ImageOutPathB); end


%% scroll directory tree
fullartlist=Scroll_ImageDirs(ImageSourcePath,'*.*g');
fullartlist=adapt_by_exclusion_list(fullartlist,ImageSourcePath)


fullartfilenamelist=struct2cell(fullartlist);
artnamelist=fullartfilenamelist(2,:)';
[FF,~]=size(artnamelist);

dum=1;
cnt=0;
for ii=1:FF;
    FileName=fullartlist(ii).filname;
    FullDirName=fullartlist(ii).dirname;
    ThisdirName=get_immediate_dir(FullDirName);
    
    %collect some naming styles
    [dir_date, dirtext]=check_date_name( ThisdirName);
    [file_name_date, file_name_text]=check_date_name(FileName);
    
    improps=imfinfo(strcat(FullDirName,'\',FileName));
    file_attrib_date=datestr(datenum(improps.FileModDate,'dd-mmm-yyyy HH:MM:SS'),'yyyy_mm_dd');
    file_attrib_time=datestr(datenum(improps.FileModDate,'dd-mmm-yyyy HH:MM:SS'),'THHMM');
    
    outim=imread(strcat(FullDirName,'\',FileName));
    
%% name cleaning:
    %remove anything beyond '_copy' (includes extension)
    FileNameOut=FileName;
    if 0
        k = strfind(FileNameOut, '_copy');
        if ~isempty(k)
            FileNameOut=strcat(FileNameOut(1:k-1),'.jpg');
        end
        %replace double __ by single
        k = strfind(FileNameOut, '__');
        if ~isempty(k)
            FileNameOut=strcat(FileNameOut(1:k),strcat(FileNameOut(k+2:end)));
            %disp(FileNameOut);
        end
        
        %replace double space by single
        k = strfind(FileNameOut, '  ');
        if ~isempty(k)
            FileNameOut=[FileNameOut(1:k),strcat(FileNameOut(k+2:end))];
            %disp(FileNameOut);
        end
        
        %add year code if not full '1900_00_00';
        namestart=find(isletter(FileNameOut), 1 );
        if namestart==9  %days missing
            FileNameOut=strcat(FileNameOut(1:namestart-2),'_00 ',FileNameOut(namestart-1:end));
            
        end        
        if (namestart==5)%days missing, no space
            FileNameOut=[FileNameOut(1:namestart-1),'_00_00',FileNameOut(namestart-1:end)];
            %disp(FileNameOut);
        end
        if (namestart==6)%days missing, space
            FileNameOut=[FileNameOut(1:namestart-2),'_00_00',FileNameOut(namestart-1:end)];
            %disp(FileNameOut);
        end
        
        namestart=find(isletter(FileNameOut), 1 );
        if strcmp(FileNameOut(namestart-1),'_')  %remove underscore start
            FileNameOut=[FileNameOut(1:namestart-2),blanks(1),FileNameOut(namestart:end)];
        end   
        
         if namestart==12 | namestart==14 %correct naming
             outname=strcat(ImageOutPathA,FileNameOut);
             disp(FileNameOut);             
             imwrite(outim, outname, 'jpg');
             cnt=cnt+1;
         else   %not yet correct
             outname=strcat(ImageOutPathB,FileNameOut);
             disp(FileNameOut);
             %imwrite(outim, outname, 'jpg');
         end 
         
    end

    %% finally, save the newly named files
    if action.resave_renamed_files
    FileNameOut=strcat(FileNameOut(1:end-4),'.jpg');
    outname=strcat(ImageOutPathA,FileNameOut);
         disp(FileNameOut);  
          imwrite(outim, outname, 'jpg');
    end
end
cnt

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
       if namestart==11  %correct
            date_part=Name(1:9);
            text_part=Name(11:end);
       else
            date_part=[];
            text_part=Name;
       end
       
 
       
    