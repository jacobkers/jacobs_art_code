function artdir_resize_all_files_in_dir;
%This works on a directory that includes files and a directory 'Resized'
%Jacob, 6-1-07

ho=500; 
wo=800;
%initval.inpath='D:\Jacob\_061221Home\Art\MatLabMaterial';
initval.inpath='C:\Users\jkerssemakers\Dropbox\JK_Art_recent\2022_04_10 Beatrix Ziekenhuis\';
cd(initval.inpath);
PathName=initval.inpath;
names=dir('*.jpg');
if isdir([PathName,'Resized']), 
    rmdir([PathName,'Resized'],'s');    
end
mkdir([PathName, 'Resized']);
for ii=1:length(names)
%main --------------------------
    FileName=names(ii).name;
    FileCode=double(FileName)';
    im=imread(FileName);
    outim=Scale_it(im,wo,ho);
    [h,w,d]=size(outim);
    lf=length(FileName);
    hi=int2str(h-30);
    wi=int2str(w-30);
    outname=strcat(FileName(1:lf-4),'w',wi,'h',hi,'.jpg');
    i
    disp(outname);
    %disp(FileCode);
    cd('Resized');
    imwrite(outim, outname, 'jpg')
    cd(PathName);
end
    %-------------------------------   