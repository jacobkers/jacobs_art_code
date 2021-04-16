function [thumb,pic,sizes]=Make_Comments(im,comments)
% this function creates a combination of an image with explaining text.
%input: image; 
%input: textfile with same name
%input: webpage-background with paintings; where comment is to be added.
%output: two images, one large one small, containing a thumbnail of the
%picture and the test. Names contain size and place on the website.

%Jacob Kerssemakers

%1) load images
initval.inpath='C:\Matlab6p5\work';, PathName=initval.inpath;
[ImFile,PathName,im]=Get_file(initval); 
im=double(im)+1;

%2) create background, final format
w=700;, h=425;, d=3;
pic=zeros(h,w,d);, pic(:,:,3)=200;
pic2=uint8(round(pic-1));


%4) rescale picture
w0=ceil(w/2)+20;        %offset
h0=20;
ht=ceil(h/1.2);         %size
wt=ceil(w/2.5);
im2=Scale_it(im,wt,ht);
[h2,w2,d2]=size(im2);

%5) place picture in plane

for i=1:d
    dp=min(d2,i);                                   %if black&white, add to all channels
    pic2(h0:h0+h2-1,w0:w0+w2-1,i)=im2(:,:,dp);
end

crop=h0+h2 ;                                        %estimate what is needed

%3) add text left
[TxtFileName,PathName] = uigetfile('*.txt','Select the directory and file');
cd(PathName); 
fid = fopen(TxtFileName, 'rt');
lin=0;
while feof(fid) == 0                %proof_read to get length of text to be pasted
    lin=lin+20;
    tx = fgetl(fid);
end 
fclose(fid); 
crop=min(crop,lin);

pic2=pic2(1:crop+30,:,:);           %crop the plot to a fitting size
figure('Position',[100 100 w crop+30]);
set(gca,'PlotBoxAspectRatio', [1 1]) 
imagesc(pic2);

fid = fopen(TxtFileName, 'rt');
lin=0;
while feof(fid) == 0                %paste text in figure
    lin=lin+20;
    tx = fgetl(fid);
    text(10,lin,tx);
end
fclose(fid); 

%6) Save result
    lf=length(ImFile);
    outname=strcat(ImFile(1:lf-4),'_COMMENT_','.jpg');
    disp(outname);
    saveas(gcf,outname,'jpg');
    





%7) save all

thumb=1;
pic=1;
sizes=1;