function artdir_clean_artdir_from_copies(pic_list);
%This program will read in files from a pre-made list and remove doubles etc by removing excess
%labels from names and re-save them in the same directory!
%Jacob Kers, 17-11-2017

if nargin<1
    testpath='D:\jkerssemakers\My Documents\JK Art Archive\Art_Images 2016 and before\1980_2006 works\';
    outpath='D:\jkerssemakers\My Documents\JK Art Recent\Art_Matlab And Templates\2016_11_17 KersCatalogueMaker\Cleaned\';
    pic_list=Scroll_ImageDirs(testpath,'19*jpg');
end


[~,allfiles]=size(pic_list);
for ii=1:allfiles
    disp(strcat(num2str(allfiles-ii),'files to go'));
    DirName=pic_list(ii).dirname;
    FileName=pic_list(ii).filname;
    im=imread(strcat(DirName,'\',FileName));
    
    k1 = strfind(FileName, '_copy'); %find the first word '_copy'
    if ~isempty(k1)
       k2 = strfind(FileName, '('); %check for '()' (file copiess
       if ~isempty(k2)
        FileNameout=strcat(FileName(1:k2-1),'.jpg');
       else
        FileNameout=strcat(FileName(1:k1-1),'.jpg');
       end
    else
        FileNameout=FileName;
    end
    imwrite(im,strcat(outpath, FileNameout), 'jpg')
end   