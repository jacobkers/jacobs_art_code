function [pre_im,hh_out,cc_out]=MakeNumberPicture(hh_in,cc_in,no,stripunits,orientation,modus,initval)
%this function builds a number-picture from a specified number with a
%specified height in pixels. JacobKers 2016. This number can then be used as a
%black&white pixel mask to add numbers to a pixel map



whitetop=2;  %add extra whitespace (within one-strip height
if nargin < 2
    hh_in=165;
    cc_in=800;
    close all;
    stripunits=1;
    no_str='5222'; 
    Lstr=length(no_str);
    no=str2num(no_str);   
    orientation='vertical';
    %orientation='horizontal';
    modus='calculate';
    %modus='loadnumbers';
    %modus='writetext';
    tic
end

%1) split the number
if isnumeric(no)
    decimals=ceil(log10(no+0.01));
    peelno=no;
    decimalarray=zeros(1,decimals);
    for jj=1:decimals
        peel=peelno-10^jj*floor(no/10^jj);
        peelno=peelno-peel;
        decimalarray(decimals-jj+1)=round(peel/10^(jj-1));
    end
else
    
end



%2 load corresponding pictures

switch modus
    case 'loadnumbers'
        cur_code_pth=pwd; cd .., main_code_path=pwd;
        toolpath=[main_code_path '\tools\'];
        cd(cur_code_pth);
        numberpath=[toolpath '\Numberlist_SingleMask\'];
        cd(numberpath); filnames=dir('*.tif'); cd(cur_code_pth);
        firstim=double(imread(strcat(numberpath,filnames(1).name)));
        [h0,w0,~]=size(firstim);
    case 'calculate'
    h0=initval.numbersize(2);
    w0=initval.numbersize(1);
end


Lno=length(decimalarray);
numberpic_width=4;  %digits
numbered_field=ones(h0,ceil(w0*(numberpic_width)));
for ii=1:Lno
    switch modus
        case 'loadnumbers'  %build real output
            nme=strcat(numberpath,'No',num2str(decimalarray(ii)),'.tif');
            im3=double(imread(nme)+1);    
            msk=im3(:,:,1); msk=msk/max(msk(:));   
            lox=1+(ii-1)*w0; 
            hix=lox+w0-1;
            loy=1; hiy=h0;   
            numbered_field(loy:hiy,lox:hix)=msk;
            [hh_out,cc_out]=size(numbered_field);
        case 'calculate'  %
            %leave it blank
    end    
end

%build image meant to cover one strip unit
switch orientation
    case 'horizontal'
        blanco=0*numbered_field+max(numbered_field(:));
        [hb,wb]=size(blanco);
        blanco_top=zeros(ceil(hb/10),wb)+max(numbered_field(:));
        blanco_bot=zeros(ceil(hb/10),wb)+max(numbered_field(:));
        pre_im=[blanco_top; numbered_field ; blanco_bot];       
    case 'vertical', numbered_field=flipud((numbered_field)');
        pre_im=numbered_field;
end
if whitetop>0
    blanco=0*pre_im+max(pre_im(:));
    blanco=repmat(blanco, whitetop,1);
    pre_im_onestrip=[blanco; pre_im];    
else
    pre_im_onestrip=pre_im;  
end


%add strips for multilanes
if stripunits>1
    blanco=0*pre_im_onestrip+max(pre_im_onestrip(:));
    blancostack=repmat(blanco, (stripunits-1),1);
    pre_im=[blancostack; pre_im_onestrip];
else
    pre_im=pre_im_onestrip;
end

%%% under construction--------------------------
switch modus
    case 'loadnumbers' 
        pre_im=Scale_it_cat(pre_im,10E6,hh_in);
        pre_im=round(pre_im/max(pre_im(:)));
        [hh_out,cc_out,~]=size(pre_im);
        pre_im=uint8(255*pre_im - 1);
    case 'calculate'
        [hh_pre,cc_pre]=size(pre_im);
        pre_im=[];
        scalar=hh_pre/hh_in;
        hh_out=round(hh_pre/scalar);
        cc_out=round(cc_pre/scalar);
end
if nargin<2
    toc
    fakim=100+ones(hh_in,cc_in);
    switch modus
        case 'loadnumbers'
            total_im=[pre_im fakim];
        case 'calculate'
            total_im=[zeros(hh_out,cc_out) fakim];
    end
    
    
    pcolor(flipud(double(total_im)));
    shading flat, colormap bone; axis equal ; axis tight; pause(0.3);
end

