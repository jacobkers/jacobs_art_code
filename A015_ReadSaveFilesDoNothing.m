function dum=A015_ReadSaveFilesDoNothing
%This scripts reads and saves an alphabetic list of images just to make a specific order of dates

%Jacob, 5-3-2013

close all;
InPath='D:\jkerssemakers\My Documents\JK Art Recent\2016_11_16 WebsiteStuff\'
ImageSourcePath='D:\jkerssemakers\My Documents\JK Art Recent\2016_11_16 WebsiteStuff\DataBaseWorks\'
ImageOutPath='D:\jkerssemakers\My Documents\JK Art Recent\2016_11_16 WebsiteStuff\DataBaseWorksCopy\';

fullartlist=Scroll_ImageDirs(ImageSourcePath,'*.*g');
fullartfilenamelist=struct2cell(fullartlist);
artnamelist=fullartfilenamelist(2,:)';
[FF,~]=size(artnamelist);

dum=1;
cnt=0;
for ii=1:FF;
    DirName=fullartlist(ii).dirname;
    FileName=fullartlist(ii).filname;
    outim=imread(strcat(DirName,'\',FileName));
    FileNameOut=strcat(FileName(1:end-4),'.jpg');
    outname=strcat(ImageOutPath,FileNameOut);
    disp(FileNameOut);  
    imwrite(outim, outname, 'jpg','Quality',60);
end
cnt

