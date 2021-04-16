function QuartermileDrawings20122013
%This function creates a large mosaic of drawings (A0 style)


%it loads panorama's (long, thin drawings) one by one from a
%directory. The total surface is 110 square meter. An A4 is 20x30~600cmsq,
%meaning about 1/6 sqm per scm or 40cm/ccmA4. With for example 200 dpi
%, about 100 dots/cm the image would be 2000x3000 pixels, ok. Images are
%scaled on the same height (1 cm, 200 pixels) and pasted one by one along
%the main image. If the edge is reached, the image is pre-cropped and the
%remainder pasted on the next band. This continues until all panorama's are
%pasted. The main image starts with one band of [final width & 1band
%height]

initval.numberlabel=1;  %if 0, spacers are black
initval.justify=0;
initval.cutends=0;
initval.stripwidth=10;%165; %10;  %25 %165 max
initval.spacecolor=230;%230;%  230; %220;
%initval.striplength=ceil(63*initval.stripwidth);   %2000;  64 fits nice
initval.striplength=ceil(42*initval.stripwidth);   %2000;  64 fits nice
ribb=ceil(initval.stripwidth/20);
initval.oneperline=0;


artdir='2012_2013'; %'panoramas';
switch artdir
    case 'panoramas'
initval.inpath1='D:\jkerssemakers\My Documents\Art\ArtMatlab\QuarterMileDrawing\Numberlist_proc\';  %labels
initval.inpath2='D:\jkerssemakers\My Documents\Art\2100 All Panoramas\2100 AllFullLengthPanoramas\';    %images
initval.outpath='D:\jkerssemakers\My Documents\Art\ArtMatlab\QuarterMileDrawing\';              %to save
listname=strcat(initval.inpath2,'Catalogus_Panoramas.xlsx');
    case '2012_2013'
initval.inpath1='D:\jkerssemakers\My Documents\Art\ArtMatlab\QuarterMileDrawing\Numberlist_proc2\';  %labels
initval.inpath2='D:\jkerssemakers\My Documents\Art\2013_12 RecentWorks\';    %images
initval.outpath='D:\jkerssemakers\My Documents\Art\ArtMatlab\QuarterMileDrawing\';              %to save
listname=strcat(initval.inpath2,'Catalogus Art 201213.xlsx');
end
savename=strcat(initval.outpath, 'Mosaic'); 

cd(initval.inpath1);            %read labels
PathName=initval.inpath1;
nameslab=dir('*.jpg');

cd(initval.inpath2);            %read images
PathName=initval.inpath2;
namesim=dir('*.jpg');



[numdat,textdat,datedat]=Select_data(listname);

a=struct2cell(namesim)'; filnams=a(:,1); %


label_list=[];
all_im=[];

strip_im=zeros(initval.stripwidth,initval.striplength,3)+initval.spacecolor;
ribb_im=zeros(ribb,initval.striplength,3);                   %in between rows
c0=1;   %start column
stripno=1;
imcount=length(namesim);
%imcount=15;
bands=1;
listcount=0;
 for p=1:imcount; 
    %main --------------------------
        i=imcount-p+1;
        
        %Catalogus actions %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%5
        idx=0;
        Nm=filnams(i); % name in dir
        lt=length(char(Nm))-4;  %word lenght w/o extension
        CatNm=textdat(:,1);  %names in cataloguslist
        t=strncmp(Nm,CatNm,lt);  %compare w/oextension
        [mx,idx]=max(t);          %index of matched name
        %textdat(idx,:)'          %text properties image
        %numdat(idx,:)'           %numeric properties image
        if mx==0, disp('not found in catalogus:');
            width=num2str(idx);
            height='0';
            sold='x';
            tech='x';
            skippit=0;
        else
            width=num2str((numdat(idx,5)));
            height=num2str(numdat(idx,6));
            sold=char(textdat(idx,8));
            tech=char(textdat(idx,4));
            skippit=(numdat(idx,9));
        end
           
    
        if skippit==0
            listcount=listcount+1;
            cd(initval.inpath2);
            FileName2=namesim(i).name;
            im2=imread(FileName2);                        %load image
            outim2=Scale_it(im2,1E6,initval.stripwidth);  %scale it    
            
            lf=length(FileName2);
            lbl=[num2str(listcount), blanks(1) ,'"',FileName2(12:lf-4),'"',blanks(1), ...
                tech, ';',blanks(1), width, 'x',height,'cm', blanks(1), '(',FileName2(1:4),')',blanks(1),  sold, ] ; 
            
            disp(lbl);
            %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%55
             cd(initval.inpath1);
            FileName1=nameslab(listcount).name;
            im1=imread(FileName1);                        %load label
            outim1=Scale_it(im1,1E6,initval.stripwidth);  %scale it
            %outim1=outim1-255+spacecolor;
            if initval.numberlabel==0;
                outim1=initval.spacecolor+0*outim1;  %no number 
            end
            if p==imcount
                 outim1=initval.spacecolor+0*outim1;  %no number on last image
            end
            [rL,cL, rgb1]=size(outim1);
            [~,~, rgb2]=size(outim2);
            outim=[];
            for j=1:3
                if rgb2==3, outim(:,:,j)=[outim1  outim2(:,:,j)];end
                if rgb2==1, outim(:,:,j)=[outim1  outim2(:,:)];end
            end
            lo1=cL-ceil(cL/5); lo2=rL-ceil(rL/5);   
            hi1=cL-ceil(cL/20); hi2=rL-ceil(rL/20);
            if (strcmp(sold, '(sold)'))      %Red spot
                 outim(rL-hi2:rL-lo2,lo1:hi1,2:3)=0;
            end
            if (strcmp(sold, '(NVS)'))      %Blue spot
                 outim(rL-hi2:rL-lo2,lo1:hi1,1:2)=0;
            end
            [h,c,d]=size(outim);
            if c0+c <=initval.striplength&initval.oneperline ==0       %just paste it      
               strip_im=Pastit(strip_im,outim,c0);
               label_list=[label_list ;  [i c0] stripno*initval.stripwidth];
                c0=c0+c;
            else                    %new band, or crop width and new band! 
                if initval.cutends==0
                    strip_im=Justify_Strip( strip_im,initval);
                    all_im=[all_im; ribb_im; strip_im;];
                    strip_im=zeros(initval.stripwidth,initval.striplength,3)+initval.spacecolor; %new band.....
                    c0=1;
                    stripno=stripno+1;
                    strip_im=Pastit(strip_im,outim,c0);               
                    label_list=[label_list ;  [i c0] stripno*initval.stripwidth];
                    c0=c0+c;
                else
                    bands=bands+1;
                    ccleft=initval.striplength-c0;
                    ccright=c-ccleft;
                    left=Crop_it(outim,1,1,ccleft,initval.stripwidth,d);
                    right=Crop_it(outim,ccleft+1,1,ccright,initval.stripwidth,d);
                    strip_im=Pastit(strip_im,left,c0);
                    label_list=[label_list ;  [i c0] stripno*initval.stripwidth];
                    strip_im=Justify_Strip( strip_im,initval);
                    all_im=[all_im; ribb_im; strip_im;];
                    c0=1;
                    strip_im=zeros(initval.stripwidth,initval.striplength,3)+initval.spacecolor; %new band.....
                    strip_im=Pastit(strip_im,right,1);
                    c0=c0+ccright;
                    stripno=stripno+1;
                end
            end   
               pause(0.1);  
            if mod(i,10)==0        
                 shwim = uint8(round(all_im - 1));
                imshow(shwim);
            end
        end
 end
    strip_im=Justify_Strip( strip_im,initval);
    all_im=[all_im; ribb_im; strip_im];         %last strip
    shwim = uint8(round(all_im - 1));
    imshow(shwim);   
     
    
    dt = datestr(now, 'mmmm_dd_yyyy_HH_MM_SS');
    nm=strcat(savename,dt,'.jpg');
    imwrite(shwim, nm, 'jpg');  
    
    bands
    [r,c,~]=size(all_im);
    total_length_inbandunits=r*c/(initval.stripwidth)^2 
    
    ratio=c/r
    bandheightcm=118.9*initval.stripwidth/c
    
  function [numdat,textdat,datedat]=Select_data(pth);

	pth
    [numdat,textdat]= xlsread(pth);
    datedat=datenum('30-Dec-1899') + numdat;
    
    
   %commands that work
    % datenum('12-june-12')
    %datestr(datedat(4,1),2)
    
  function strip_im=Justify_Strip( strip_im,initval);
   % As it says; 
    if initval.justify==1
        strip_curve=max(strip_im)-min(strip_im);
        p=0; cnt=0;
        [r,c,d]=size(strip_im);
        crve=squeeze(mean(strip_im(:,:,1)));
        while p==0  %find first nonzero value
            if crve(c-cnt)~=initval.spacecolor, p=1; end
            cnt=cnt+1;   
        end
       shft=ceil(cnt/2);

       strip_im=[strip_im(:,c-shft+1:c,:) strip_im(:,1:c-shft,:)]; 
    else
        strip_im=strip_im;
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
outim = uint8(round(outim - 1));    %---
         

function all_im=Pastit(all_im,pastim,c0);
    [~,cp,d]=size(pastim);
    if d>1 %color
            all_im(:,c0:c0+cp-1,:)=pastim;
    else
        for t=1:3  %black-white
            all_im(:,c0:c0-1+cp,t)=pastim;
        end
    end
        
          
    
  