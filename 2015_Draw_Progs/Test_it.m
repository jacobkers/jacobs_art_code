function dum=Test_it
%This function is a stub to test other functions
%Jacob Kerssemakers, 26-1-2007



%Get testfile----------------------------
initval.inpath='C:\Matlab6p5\work';
[FileName,PathName,im]=Get_file(initval);
cd(PathName);
im=double(im)+1;
[h,w,d]=size(im); 
%--------------------------------
maxrib=20;
N=maxrib^2;
Number=zeros(1,maxrib);
Sigma=zeros(1,maxrib);

%function to test----------------
for i=1:maxrib
    outim=BlockDif_it(im,i,i);
    Number(i)=i^2;
    Sigma(i)=mean(mean(std(outim)))*sqrt((h+w)/(2*i));
end
%---------------------------------

% Plot menu--------------------------------
close all;

plot_im=uint8(round(im-1));
plot_outim=uint8(round(outim-1));
plot_im3=uint8(round(outim-im-1));

figure;
subplot(2,2,1);
imagesc(plot_im)
title('Original');
subplot(2,2,2);
imagesc(plot_outim);
title('Result');
subplot(2,2,3);
plot(Number,Sigma, '-o');
title('Result2');
%---------------------------------------------
dum=1;