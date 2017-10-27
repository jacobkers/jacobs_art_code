function dum=A020_ReadSaveFilesChangeNames
%This scripts reads and saves an alphabetic list of images just to make a specific order of dates

%Jacob, 5-3-2013

close all;
InPath='D:\jkerssemakers\My Documents\JK Art Recent\2016_11_16 WebsiteStuff\'
ImageSourcePath='D:\jkerssemakers\My Documents\JK Art Recent\2016_11_16 WebsiteStuff\DataBaseWorks\'
ImageOutPathA='D:\jkerssemakers\My Documents\JK Art Recent\2016_11_16 WebsiteStuff\DataBaseWorks\GoodNames\';
ImageOutPathB='D:\jkerssemakers\My Documents\JK Art Recent\2016_11_16 WebsiteStuff\DataBaseWorks\Names2change\';

fullartlist=Scroll_ImageDirs(ImageSourcePath,'*.*g');
fullartfilenamelist=struct2cell(fullartlist);
artnamelist=fullartfilenamelist(2,:)';
[FF,~]=size(artnamelist);

dum=1;
cnt=0;
for ii=1:FF;
%main --------------------------
    DirName=fullartlist(ii).dirname;
    FileName=fullartlist(ii).filname;
    outim=imread(strcat(DirName,'\',FileName));
    
    %name cleaning:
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
    
    FileNameOut=strcat(FileNameOut(1:end-4),'.jpg');
    outname=strcat(ImageOutPathA,FileNameOut);
         disp(FileNameOut);  
          imwrite(outim, outname, 'jpg');
end
cnt

