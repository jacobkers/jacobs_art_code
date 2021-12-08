function ZeefdrukTemplate_ToPrint
close all
 
%---------------------------------- 
impth='D:\jkerssemakers\My Documents\JK Art Recent\2016_12 Zeefdruk Den Haag\ToMullens\to do\';
outpth='D:\jkerssemakers\My Documents\JK Art Recent\2016_12 Zeefdruk Den Haag\ToMullens\done\';
%---------------------------------- 
impth='D:\jkerssemakers\My Documents\JK Art Recent\2016_12 Mahipal\';
outpth='D:\jkerssemakers\My Documents\JK Art Recent\2016_12 Mahipal\';


            files = dir(strcat(impth,'*.png')); 	
            [ff,kk]=size(files);              
 for ii=1:ff      
            imname=files(ii).name %300
            im=double(imread(strcat(impth,imname))); 
 
%-------------------------------------------------- 
% cd('D:\jkerssemakers\My Documents\JK Art Recent\2015_12 Zeefdruk Den Haag\');
%  [imname,impth,FilterIndex] = uigetfile('*.tif');
%  im=imread(strcat(impth,imname));
 %------------------------------------
 
figure(1);

[rr,cc,dd]=size(im);
imR=im(:,:,1);
if dd>1
imG=im(:,:,2);
imB=im(:,:,3);
else
    imG=imR;
    imB=imR;    
end

subplot(2,2,1); imshow(im);
subplot(2,2,2); imshow(imR);
subplot(2,2,3); imshow(imG);
subplot(2,2,4); imshow(imB);

imGrey=ceil(imB+imG+imR)/3;


mn=min(imGrey(:));
mx=max(imGrey(:));
md=median(imGrey(:));
mrgin=(mx-mn)/5;


White=(imGrey>=mx-mrgin);
Black=(imGrey<=mn+mrgin);

Tone=imGrey&~White&~Black;  %Remove thin bits
B1=bwmorph(Tone,'erode',4);
Tone=bwmorph(B1,'dilate',4);

B1=bwmorph(Black,'dilate',4);
Black=bwmorph(B1,'erode',4);

% 

% B0=(Overlap|White);
% B1=bwmorph(B0,'dilate',2);
% B2=bwmorph(B1,'erode',2);

FrontRibbon=255*(1.0*Tone);
BackRibbon=255*(1-1.0*Black); 




figure(2);
subplot(2,2,1); imshow(White); title('white ');
subplot(2,2,2); imshow(Black);   title('dark');
subplot(2,2,3); imshow(Tone);   title('Tone');




pause(1);

outname1=strcat(impth,imname(1:end-4),'_FrontRibbon.tif');
imwrite(FrontRibbon,outname1,'tif','Compression', 'none');
outname2=strcat(outpth,imname(1:end-4),'_BackRibbon.tif');
imwrite(BackRibbon,outname2,'tif','Compression', 'none');
dum=1;
end
 