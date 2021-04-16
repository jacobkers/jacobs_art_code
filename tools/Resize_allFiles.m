function Resize_allFiles;
%This works on a directory that includes files and a directory 'Resized'
%Jacob, 6-1-07

ho=300; 
wo=300;
%initval.inpath='D:\Jacob\_061221Home\Art\MatLabMaterial';
%initval.inpath='D:\jkerssemakers\My Documents\Art_and_Leisure\Art\2100 All Panoramas\OnlyFullPanoramasSelection';
initval.inpath='C:\Users\jkerssemakers\Dropbox\JK Art_recent\2019_10_26 Drukwerk Mama\werken\';
initval.outpath='C:\Users\jkerssemakers\Dropbox\JK Art_recent\2019_10_26 Drukwerk Mama\werken\Resized\';

cd(initval.inpath);
PathName=initval.inpath;
names=dir('*.jpg')
%rmdir('Resized','s');
mkdir(initval.outpath);

for i=1:length(names)
%main --------------------------
    FileName=names(length(names)-i+1).name;
    FileCode=double(FileName)';
    im=imread(FileName);
    outim=Scale_it(im,wo,ho);
    [h,w,d]=size(outim);
    lf=length(FileName);
    hi=int2str(h-30);
    wi=int2str(w-30);
    outname=strcat(FileName(1:lf-4),'w',wi,'h',hi,'.jpg');
    outname=strcat(FileName(1:lf-4),'_klein.jpg');
    i
    disp(outname);
    %disp(FileCode);
    cd(initval.outpath);
    imwrite(outim, outname, 'jpg')
    cd(PathName);
end

function outim=Scale_it(im,w,h);
%This function scales an image via interpolation
%it needs an X and an Y scale. The smallest is taken.
%Jacob 6-1-2007
[sx,sy,rgb]=size(im); %sx=height!

step=max([sx/h sy/w]');
    %stepsize needed to get 'initval.hgt' gridlines in old image (can be larger or smaller than 1)
[XI,YI] = meshgrid(1:step:sy,1:step:sx);

for i=1:rgb
	buf=double(im(:,:,i))+1;  %R/G or B image
	outbuf=interp2(buf,XI,YI);
	outim(:,:,i)=outbuf;
end
outim = uint8(round(outim - 1));
    %-------------------------------   