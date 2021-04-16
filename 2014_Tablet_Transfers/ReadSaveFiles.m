function dum=ReadSaveImages
%This scripts reads and saves an alphabetic list of images just to make a specific order of dates

%Jacob, 5-3-2013

initval.inpath='D:\jkerssemakers\My Documents\0JK_Art\Tablet_Transfers\Art\';
initval.outpath='D:\jkerssemakers\My Documents\0JK_Art\Tablet_Transfers\Art_Ren\';


cd(initval.inpath);
PathName=initval.inpath;
dirs=dir
dum=1;

for i=3:length(dirs)
%main --------------------------
    DirName=dirs(i).name;
    Dirpath=strcat(initval.inpath,DirName,'\');
    cd(Dirpath);
    outdir=strcat(initval.outpath,DirName,'\');
    mkdir(outdir);
    FilNames=dir('*.jpg');
    for j=1:length(FilNames)
    c=length(FilNames)-j+1;
    FileName=FilNames(c).name ; 
    lf=length(FileName);
    outim=imread(FileName);
    %outim=Scale_it(outim,1280,800);  %Galaxy screensize
    outname=strcat(initval.outpath,DirName,'\',FileName(1:lf-4),'_ren','.jpg');
    c
    disp(outname);
    %disp(FileCode);
    imwrite(outim, outname, 'jpg')
    end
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
