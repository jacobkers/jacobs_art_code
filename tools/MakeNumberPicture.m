function numberpic=MakeNumberPicture(inpic,no,stripunits,orientation)
%this function builds a number-picture from a specified number with a
%specified height in pixels. JacobKers 2016. This number can then be used as a
%black&white pixel mask to add numbers to a pixel map
whitetop=1;
if nargin < 2
    inpic=zeros(165,800,3);  inpic(:,:,3)=90;
    close all;
    stripunits=0;
    no=2;   
    orientation='vertical';
end


[hh,cc,~]=size(inpic);
%1) split the number
decimals=ceil(log10(no+0.01));
peelno=no;
decimalarray=zeros(1,decimals);
for jj=1:decimals
    peel=peelno-10^jj*floor(no/10^jj);
    peelno=peelno-peel;
    decimalarray(decimals-jj+1)=round(peel/10^(jj-1));
end

%2 load corresponding pictures
initval.inpath=[pwd '\Numberlist_SingleMask\'];
currentFolder = pwd; cd(initval.inpath); filnames=dir('*.tif'); cd(currentFolder);
if 0
    firstim=double(imread(strcat(initval.inpath,filnames(1).name)));
    [h0,w0,~]=size(firstim);
else
    h0=90;
    w0=60;
end


Lno=length(decimalarray);
numberpic_width=4;  %digits
numberpic=ones(h0,ceil(w0*(numberpic_width+0.5)));
for ii=1:Lno
    nme=strcat(initval.inpath,'No',num2str(decimalarray(ii)),'.tif');
    im3=double(imread(nme)+1);    
    msk=im3(:,:,1); msk=msk/max(msk(:));   
    lox=ceil(0.0*w0)+1+(ii-1)*w0; 
    hix=lox+w0-1;
    loy=1; hiy=h0;   
    numberpic(loy:hiy,lox:hix)=msk;
end

switch orientation
    case 'horizontal'
    case 'vertical', numberpic=flipud((numberpic)');
end



numberpic=Scale_it_cat(numberpic,cc,hh);
numberpic=round(numberpic/max(numberpic(:)));
[hhn,ccn]=size(numberpic);
[XX,YY]=meshgrid(1:ccn,1:hhn);
sel=find(numberpic==0);

totalim = uint8(round(inpic - 1));

if whitetop
    blanco=0*numberpic+max(numberpic(:));
    blanco=repmat(blanco, stripunits,1);
    numberpic=[blanco; numberpic];
    numberpic=Scale_it_cat(numberpic,cc,hh);
end

numberpic=uint8(255*numberpic - 1);
if nargin<2
subplot(1,2,1); imshow(totalim);
subplot(1,2,2); pcolor(flipud(double(numberpic)));
shading flat, colormap bone; axis equal ; axis tight; pause(0.3);
end


