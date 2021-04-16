function CropFiles;
%This works on a directory that includes files and a directory 'Cropped'
%User sets upper and lower borders
%Jacob, 6-1-07


initval.basepath='D:\jkerssemakers\My Documents\JK Art Recent\Art_Matlab And Templates\2013 BatchFileCropper\'
initval.inpath='To_Crop\';
initval.outpath='Cropped\';

inp=strcat(initval.basepath,initval.inpath);
otp=strcat(initval.basepath,initval.outpath);

cd(inp);
PathName=initval.inpath;
names=dir('*.jpg')
if isdir('Cropped'), rmdir('Cropped','s');end
mkdir('Cropped');

%show first image, user-set borders
FileName=names(1).name;
im1=imread(FileName);
    nwim = uint8(round(im1 - 1));
    imshow(nwim); 
[x,y,~]=ginput(2);
[r,c,d]=size(im1);
LTRB=[ceil(x(1)) ceil(y(1)) ceil(x(2)) ceil(y(2))]; %Left top right bottom of section to crop
dlmwrite(strcat(otp, 'CropCoordinatesLTRB.txt'),LTRB);


for i=1:length(names)
%main --------------------------
    FileName=names(i).name;
    im=imread(FileName);
    outim=Crop_it(im,LTRB);
    [h,w,d]=size(outim);
    lf=length(FileName);
    hi=int2str(h-30);
    wi=int2str(w-30);
    otn=strcat(otp,FileName(1:lf-4),'_Cropped','.jpg');
    imwrite(outim,otn, 'jpg');    
    i,  length(names);
end
    %-------------------------------   
    
    function outim=Crop_it(im,LTRB);
%Get ROI; JacobKers 2012
left=LTRB(1);
top=LTRB(2);
right=LTRB(3);
bottom=LTRB(4);

[r,c,rgb]=size(im); %sx=height!

for i=1:rgb
	outbuf=double(im(top:bottom,left:right,i))+1;  %R/G or B image
	outim(:,:,i)=outbuf;
end
outim = uint8(round(outim - 1));

