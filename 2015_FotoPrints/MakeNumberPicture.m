function numpic=MakeNumberPicture(inpic,no)
%this function builds a number-picture from a specified number (max 3 digits), with a
%specified height in pixels. JacobKers 2016. This number can then be used as a
%black&white pixel mask to add numbers to a pixel map
if nargin < 3
    inpic=zeros(80,800,3);  inpic(:,:,3)=90;
    close all;
    no=1234567; 
    [hh,cc,~]=size(inpic);
end

%1) split the number
decimals=ceil(log10(no+0.01));
peelno=no;
decimalarray=zeros(1,decimals);
for jj=1:decimals
    peel=peelno-10^jj*floor(no/10^jj);
    peelno=peelno-peel;
    decimalarray(decimals-jj+1)=round(peel/10^(jj-1));
end
decimalarray

%2 load corresponding pictures
initval.inpath='D:\jkerssemakers\My Documents\JK Art Recent\2015_10_20 FotoPrints\Numberlist_SingleMask\';
currentFolder = pwd; cd(initval.inpath); filnames=dir('*.tif'); cd(currentFolder);
fils=length(filnames);
firstim=double(imread(strcat(initval.inpath,filnames(1).name)));
[h0,w0,~]=size(firstim);


Lno=length(decimalarray);
numberpic=ones(h0,ceil(w0*(Lno+0.5)));
for ii=1:Lno
    nme=strcat(initval.inpath,'No',num2str(decimalarray(ii)),'.tif');
    im3=double(imread(nme)+1);
    
    msk=im3(:,:,1); msk=msk/max(msk(:));   
    lox=ceil(0.5*w0)+1+(ii-1)*w0; hix=lox+w0-1;
    loy=1, hiy=h0;
    
    numberpic(loy:hiy,lox:hix)=msk;
end




numberpic=Scale_it(numberpic,cc,hh);
numberpic=round(numberpic/max(numberpic(:)));
[hhn,ccn]=size(numberpic);
[XX,YY]=meshgrid(1:ccn,1:hhn];
sel=find(numberpic==0));
xcoords=XX(sel);
ycoords=YY(sel);
inpic(xcoords

totalim = uint8(round(inpic - 1));
subplot(1,2,1); imshow(totalim);
subplot(1,2,2); pcolor(flipud(double(numberpic)));
shading flat, colormap bone; axis equal ; pause(0.3);


