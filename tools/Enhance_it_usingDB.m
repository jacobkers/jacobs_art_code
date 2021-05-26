function  Enhance_it_usingDB(outim,DB_props_thisim)  %enhanceim=

if nargin ==0
    close all;
    pth='C:\Users\jkerssemakers\Dropbox\JK_Art_recent\2021_ArtDataBaseWebsite';
    
    switch 1.5
        case 1.1
            nme='\DataBase_Works\2015_04_02 Fietsenkettingen.jpg';  %BW in color
            DB_props_thisim.Type={'assembly'};
            DB_props_thisim.Technique={'B/W Drawing'};
        case 1.2
            nme='\DataBase_Works\2007_2008_00 Wackers1_VanAmstel_Lokatie_073.jpg';  %yellow drawing   
            DB_props_thisim.Type={'drawing small/med'};
            DB_props_thisim.Technique={'B/W Drawing'};
        case 1.3
            nme='\DataBase_Works\2007_00_00 TekenlesBerlin_Ottenbreit_037.jpg';  %yellow drawing   
            DB_props_thisim.Type={'drawing small/med'};
            DB_props_thisim.Technique={'B/W Drawing'};   
        case 1.4
            nme='\DataBase_Works\2011_06_00 Barcelona Bus Sampling.jpg';  %pano BW  
            DB_props_thisim.Type={'panorama'};
            DB_props_thisim.Technique={'B/W Drawing'};
       case 1.5
            nme='\DataBase_Works\2020_03_12 T1615 B13 Zutphen Arriva.jpg';  %quick 
            DB_props_thisim.Type={'quicknote'};
            DB_props_thisim.Technique={'Col.Drawing'};     
       case 1.6
            nme='\DataBase_Works\2021_05_13 Noorden ZevenHoven.jpg';  %pano  
            DB_props_thisim.Type={'panorama'};
            DB_props_thisim.Technique={'Col.Drawing'};     
       case 1.7
            nme='\DataBase_Works\2011_12_00 Lanzarote Casa Hilario.jpg';  %pano  
            DB_props_thisim.Type={'panorama'};
            DB_props_thisim.Technique={'Col.Drawing'};  
      case 1.8
            nme='\DataBase_Works\2019_03_28 T1035 Bloeiende Kers.jpg';  %pano  
            DB_props_thisim.Type={'quicknote'};
            DB_props_thisim.Technique={'Col.Drawing'};   
      case 1.9
            nme='\DataBase_Works\2019_03_25 Kloostertuin Kers B.jpg';  %pano  
            DB_props_thisim.Type={'drawing small/med'};
            DB_props_thisim.Technique={'B/W Drawing'};                  
        case 2.1
            nme='\DataBase_Works\2013_06_22 Noordwijk Hobie Cat Loods.jpg';  %dark painting  
            DB_props_thisim.Type={'panorama'};
            DB_props_thisim.Technique={'Oil/Acrylic'};
            DB_props_thisim.Material={'Oil/Acrylic'};      
    end
    outim=double(imread(strcat(pth,nme))+1);   
end

flatten_it=0;
enhanceoption='MaxContrast';

 switch char(DB_props_thisim.Technique)
      case 'B/W Drawing'
         enhanceoption='DuoTone'; 
         flatten_it=1;
     case 'Col.Drawing'         
         enhanceoption='FlatLift';
         flatten_it=1;   
 end

[ww,hh,dd]=size(outim);

%flatten it
if flatten_it %strcmp(DB_props_thisim.Technique, 'B/W Drawing')
    smooth_radius=mean([hh ww])/4;
    if 0 strcmp(char(DB_props_thisim.Type),'quicknote')
        [flatim,~]=Flatten_It_fourCorners(outim);
    else
        im_paper=GetCanvasImage(outim,smooth_radius); 
        flatim=outim-im_paper+200; %max(outim(:));  
    end
      
else
    flatim=outim;
end

%for color
ColorRanges=Get_ranges((flatim));
colormin=min(ColorRanges(:,1)); %min of red/green/blue
colormax=max(ColorRanges(:,3)); %max of red/green/blue

%for duotone: paper(high) and ink(low)
DuoTones=Get_tones(flatim);
inkmin=min(DuoTones(:,1));
inkmax=max(DuoTones(:,2));


ink_damper=0.9;
aq_damper=0.7;
oil_damper=0.5;
damper=0.8;

enhanceim=0*flatim;
switch enhanceoption
    case 'FlatLift'
         for jj=1:dd  
             %enhanceim(:,:,jj)=(flatim(:,:,jj)-papertone+(255)-paperspread);             
             %rangeblowup=(255)/(colormax-aq_damper*colormin);             
             %enhanceim(:,:,jj)=rangeblowup*(flatim(:,:,jj)-aq_damper*colormin); 
             enhanceim(:,:,jj)=255*(flatim(:,:,jj)-damper*colormin)/(colormax-damper*colormin); 
        end     
    case 'DuoTone' 
        for jj=1:dd  
            %enhanceim(:,:,jj)=(255-paperspread/4)*(flatim(:,:,jj)-ink_damper*inkmin)/(papertone-ink_damper*inkmin); 
            enhanceim(:,:,jj)=255*(flatim(:,:,jj)-damper*inkmin)/(inkmax-damper*inkmin); 
        end     
    case 'MaxContrast' 
        for jj=1:dd  
            enhanceim(:,:,jj)=255*(flatim(:,:,jj)-damper*colormin)/(colormax-damper*colormin); 
        end     
end

%get bulk histogram
%get edge histogram

%check format
%load_format(DB_info)
%likely_BW
%likely_Whitedges
%likely_too_dark



%im_paper = uint8(round(im_paper - 1)); 
outim = uint8(round(outim - 1)); 
enhanceim = uint8(round(enhanceim - 1)); 

if nargin ==0    
    figure(2); 
        subplot(2,1,1); imshow(uint8(round(outim - 1))); shading flat;
        %subplot(3,1,2); imshow(im_paper); shading flat;
        subplot(2,1,2); imshow(enhanceim); shading flat


imwrite(enhanceim, 'test.jpg' ,'jpg');
dum=1;
end

function ColorRanges=Get_ranges(outim);
[~,~,dd]=size(outim);
ColorRanges=zeros(dd,3);
for jj=1:dd
    CC=double((outim(:,:,jj)+1));
    CC_perc=sort(CC(:)); 
    LC=length(CC_perc); 
    loperc=round(0.03*LC);
    hiperc=round(0.95*LC);
    CC_perc=CC_perc(loperc:hiperc);
    ColorRanges(jj,:)=[min(CC_perc) median(CC_perc) max(CC_perc)];
    %lo med hi 95%
end

function DuoTones=Get_tones(outim);
[~,~,dd]=size(outim);
DuoTones=zeros(dd,2);
for jj=1:dd    
    CC=double((outim(:,:,jj)+1));
    midval=(max(CC)+min(CC))/2;
    inkval=median(CC(CC<midval));
    paperval=median(CC(CC>midval));
 
    DuoTones(jj,:)=[inkval paperval];    
end
