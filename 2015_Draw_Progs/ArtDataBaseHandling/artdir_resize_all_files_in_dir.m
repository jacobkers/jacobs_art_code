function artdir_resize_all_files_in_dir;
%This works on a directory that includes files and a directory 'Resized'
%Jacob, 6-1-07

ho=500; 
wo=800;
%initval.inpath='D:\Jacob\_061221Home\Art\MatLabMaterial';
initval.inpath='D:\Jacob\Art\MatLabMaterial\Science_jpgs';
cd(initval.inpath);
PathName=initval.inpath;
names=dir('*.jpg');
rmdir('Resized','s');
mkdir('Resized');

for i=301:length(names)
%main --------------------------
    FileName=names(i).name;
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