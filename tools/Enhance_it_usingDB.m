function  enhanceim=Enhance_it_usingDB(outim,DB_props_thisim)  %enhanceim=

if nargin ==0
    close all;
    pth='C:\Users\jkerssemakers\Dropbox\JK_Art_recent\2021_ArtDataBaseWebsite';
    
    switch 1.1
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
            DB_props_thisim.Material={'Water colour/Ink'};     
       case 1.7
            nme='\DataBase_Works\2011_12_00 Lanzarote Casa Hilario.jpg';  %pano  
            DB_props_thisim.Type={'panorama'};
            DB_props_thisim.Technique={'Col.Drawing'};
            DB_props_thisim.Material={'Water colour/Ink'};         	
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
         enhanceoption='MaxContrastPaper'; 
         flatten_it=1;
     case 'Col.Drawing'
         enhanceoption='FlatLift';
         flatten_it=1;   
 end

[ww,hh,dd]=size(outim);

%flatten it
if flatten_it %strcmp(DB_props_thisim.Technique, 'B/W Drawing')
    smooth_radius=mean([hh ww])/6;
    im_paper=GetCanvasImage(outim,smooth_radius);
    flatim=outim-im_paper+max(outim(:));    
else
    flatim=outim;
end


ColorRanges=Get_ranges((flatim));
colormin=min(ColorRanges(:,1)); %min of red/green/blue
colormax=max(ColorRanges(:,3)); %max of red/green/blue


avim=mean(flatim,3);
avmax=max(avim(:));
avmin=min(avim(:));

[tonehist,binz]=hist(avim(:),100);
[flag,cleanprf]=prf_outlier_flag(avim(:),2.5,0.7,'all',0);
paperhist=hist(avim(flag==1),binz);
[~,idx1]=max(paperhist); 
papertone=binz(idx1);
paperspread=std(avim(flag==1));
inkhist=hist(avim((flag==0)&(avim(:)<papertone)),binz);
[~,idx2]=max(inkhist); 
inktone=binz(idx2);
inkmin=colormin;


ink_damper=0.9;
aq_damper=0.7;
oil_damper=0.5;
enhanceim=0*flatim;
switch enhanceoption
    case 'FlatLift'
         for jj=1:dd  
             %enhanceim(:,:,jj)=(flatim(:,:,jj)-papertone+(255)-paperspread);             
             rangeblowup=(255)/(colormax-aq_damper*colormin);             
             enhanceim(:,:,jj)=rangeblowup*(flatim(:,:,jj)-aq_damper*colormin); 
        end     
    case 'MaxContrastPaper' 
        for jj=1:dd  
            enhanceim(:,:,jj)=(255-paperspread/4)*(flatim(:,:,jj)-ink_damper*inkmin)/(papertone-ink_damper*inkmin); 
        end     
    case 'MaxContrast' 
        for jj=1:dd  
            enhanceim(:,:,jj)=255*(flatim(:,:,jj)-oil_damper*colormin)/(colormax-oil_damper*colormin); 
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
    figure(1);
    bar(binz,tonehist,'r'); hold on;
    bar(binz,inkhist,'b'); 
    hold off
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
    loperc=round(0.05*LC);
    hiperc=round(0.95*LC);
    CC_perc=CC_perc(loperc:hiperc);
    ColorRanges(jj,:)=[min(CC_perc) median(CC_perc) max(CC_perc)];
    %lo med hi 95%
end
