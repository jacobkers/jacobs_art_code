function FotoPrintMaker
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


artdir='FotoPrint2015'; %'panoramas';
switch artdir     
     case 'FotoPrint2015'
    initval.inpath1='D:\jkerssemakers\My Documents\JK Art Recent\Art_Matlab And Templates\2013 QuarterMileDrawing\Numberlist_proc2\';  %labels
    initval.inpath2='D:\jkerssemakers\My Documents\JK Art Recent\2015_2006 AllFullLengthPanoramas\';    %images
    initval.outpath='D:\jkerssemakers\My Documents\JK Art Recent\2015_10 FotoPrints\';              %to save
    listname=strcat(initval.outpath,'Catalogus_FotoPrints.xlsx');
    initval.labstil='namestartswithdate';  %'namestartswithindex'
    initval.numberlabel=0;  %if 0, spacers are black
    initval.justify=1;
    initval.cutends=0;
    initval.stripwidth=165; %300; %10;  %25 %165 max
    initval.spacecolor=255;%230;%  230; %220;
    initval.ribbcolor=255;
    initval.striplength=ceil(100*initval.stripwidth);   %2000;  64 fits nice
    ribb=ceil(initval.stripwidth/4);
    initval.oneperline=0;
end
savename=strcat(initval.outpath, artdir); 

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
ribb_im=zeros(ribb,initval.striplength,3)+initval.ribbcolor;                   %in between rows
c0=1;   %start column
stripno=1;
imcount=length(namesim);
%imcount=15;
bands=1;
listcount=0;
 for p=1:imcount; 
    %main --------------------------
        i=imcount-p+1;  %reverse
        i=p;
        %Catalogus actions %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%5
        idx=0;
        Nm=filnams(i); % name in dir
        lt=length(char(Nm))-4;  %word lenght w/o extension
        CatNm=textdat(:,2);  %names in cataloguslist
        t=strncmp(Nm,CatNm,lt);  %compare w/oextension
        [mx,idx]=max(t);          %index of matched name
        %textdat(idx,:)'          %text properties image
        %numdat(idx,:)'           %numeric properties image
        if mx==0, disp('not found in catalogus:');
            width=num2str(idx);
            height='0';
            tech='x';
            price='0';
        else
            width=num2str((numdat(idx,4)));
            height=num2str(numdat(idx,5));
            tech=char(textdat(idx,3));
            price=num2str((numdat(idx,6)));;
        end
            listcount=listcount+1;
            cd(initval.inpath2);
            FileName2=namesim(i).name;
            im2=imread(FileName2);                        %load image
            outim2=Scale_it(im2,1E6,initval.stripwidth);  %scale it    
            
            lf=length(FileName2);
           
            switch initval.labstil
                case 'namestartswithindex', 
                     lbl=[FileName2(1:3), blanks(1) ,'"',FileName2(15:lf-4),'"',blanks(1), ...
                    tech, ';',blanks(1), width, 'x',height,'cm', blanks(1), '(',FileName2(4:7),')',blanks(1), 'Eur' ,blanks(1), price,',-' ] ; 
                case 'namestartswithdate'
                    lbl=['"',FileName2(12:lf-4),'"',blanks(1), ...
                    tech, ';',blanks(1), width, 'x',height,'cm', blanks(1), '(',FileName2(1:10),')',blanks(1), 'Eur' ,blanks(1), price,',-' ] ; 
            end
            
            disp(lbl);
            %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%55
            [~,~, rgb2]=size(outim2);
            outim=[];
            for j=1:3
                if rgb2==3, outim(:,:,j)=[outim2(:,:,j)];end
                if rgb2==1, outim(:,:,j)=[outim2(:,:)];end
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
    strip_im=Justify_Strip( strip_im,initval);
    all_im=[all_im; ribb_im; strip_im];         %last strip
    shwim = uint8(round(all_im - 1));
    imshow(shwim);   
     
    
    dt = datestr(now, 'mmmm_dd_yyyy_HH_MM_SS');
    nm=strcat(savename,dt,'W',num2str(initval.striplength),'.jpg');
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
        %size(all_im(:,c0:c0+cp-1,:))
        [rr,~,~]=size(pastim);
            all_im(1:rr,c0:c0+cp-1,:)=pastim;
    else
        for t=1:3  %black-white
            all_im(1:rr,c0:c0-1+cp,t)=pastim;
        end
    end
        
          
    
  