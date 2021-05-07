function numbered_field=MakeNumberPicture(inpic,no,stripunits,initval)
%this function builds a number-picture from a specified number (max 3 digits), with a
%specified height in pixels. JacobKers 2016. This number can then be used as a
%black&white pixel mask to add numbers to a pixel map
whitetop=1;
if nargin < 2
    inpic=zeros(180,800,3);  inpic(:,:,3)=90;
    close all;
    stripunits=10;
    no=567;     
end
[hh,cc,dd]=size(inpic);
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
firstim=double(imread(strcat(initval.inpath,filnames(1).name)));
[h0,w0,~]=size(firstim);

Lno=length(decimalarray);
numbered_field=ones(ceil(1*h0),ceil(w0*(Lno)));



for ii=1:Lno
    nme=strcat(initval.inpath,'No',num2str(decimalarray(ii)),'.tif');
    im3=double(imread(nme)+1);    
    msk=im3(:,:,1); msk=msk/max(msk(:));   
    %lox=ceil(0.5*w0)+1+(ii-1)*w0;
    lox=1+(ii-1)*w0;
    hix=lox+w0-1;
    loy=1; hiy=h0;   
    numbered_field(loy:hiy,lox:hix)=msk;
end
blanco=0*numbered_field+max(numbered_field(:));
[hb,wb]=size(blanco);
blanco_top=repmat(blanco,(initval.numberfraction-1),1);
blanco_bot=zeros(ceil(hb/10),wb)+max(numbered_field(:));

%current image meant to cover one strip unit
pre_im_onestrip=[blanco_top; numbered_field ; blanco_bot];

if stripunits>1
    blanco=0*pre_im_onestrip+max(pre_im_onestrip(:));
    blancostack=repmat(blanco, (stripunits-1),1);
    pre_im=[blancostack; pre_im_onestrip];
else
    pre_im=pre_im_onestrip;
end
numbered_field=Scale_it_cat(pre_im,cc,hh);

numbered_field=round(numbered_field/max(numbered_field(:)));
[hhn,ccn]=size(numbered_field);
[XX,YY]=meshgrid(1:ccn,1:hhn);
sel=find(numbered_field==0);


%[hh_tot,cc_tot,hh_n,cc_n]=Calculate_number_size(hh,cc,no,stripunits);
numbered_field=uint8(255*numbered_field - 1);

if nargin<2
    subplot(1,2,2); pcolor(flipud(double(numbered_field)));
    shading flat, colormap bone; axis equal ; axis tight; pause(0.3);
end



