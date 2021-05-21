function Enhance_it_usingDB(outim,xc,yc,hh,ww,enhanceoption,DB_props_thisim);  %enhanceim=

if nargin <6
    close all;
    pth='C:\Users\jkerssemakers\Dropbox\JK_Art_recent\2021_ArtDataBaseWebsite';
    
    switch 1.1
        case 1.1
            nme='\DataBase_Works\2015_04_02 Fietsenkettingen.jpg';  %BW in color
            DB_props_thisim.Type={'assembly'};
            DB_props_thisim.Technique={'B/W Drawing'};
            DB_props_thisim.Material={'Ink'};
        case 1.2
            nme='\DataBase_Works\2007_2008_00 Wackers1_VanAmstel_Lokatie_073.jpg';  %yellow drawing   
            DB_props_thisim.Type={'drawing small/med'};
            DB_props_thisim.Technique={'B/W Drawing'};
            DB_props_thisim.Material={'Ink'};         
        case 1.3
            nme='\DataBase_Works\2007_00_00 TekenlesBerlin_Ottenbreit_037.jpg';  %yellow drawing   
            DB_props_thisim.Type={'drawing small/med'};
            DB_props_thisim.Technique={'B/W Drawing'};
            DB_props_thisim.Material={'Ink'};    
        case 1.4
            nme='\DataBase_Works\2011_06_00 Barcelona Bus Sampling.jpg';  %pano  
            DB_props_thisim.Type={'panorama'};
            DB_props_thisim.Technique={'B/W Drawing'};
            DB_props_thisim.Material={'Ink'};    
      
        case 2.1
            nme='\DataBase_Works\2013_06_22 Noordwijk Hobie Cat Loods.jpg';  %dark painting  
            DB_props_thisim.Type={'panorama'};
            DB_props_thisim.Technique={'Oil/Acrylic'};
            DB_props_thisim.Material={'Oil/Acrylic'};
            
            
    end
    loadim=double(imread(strcat(pth,nme))+1);
    outim=loadim;
    enhanceoption='MaxContrast';;
end
[ww,hh,dd]=size(loadim);
xc=ww/2;
yc=hh/2;


if 1 %strcmp(DB_props_thisim.Technique, 'B/W Drawing')
    smooth_radius=mean([hh ww])/6;
    im_paper=GetCanvasImage(outim,smooth_radius);
    flatim=outim-im_paper;
    %remove_background
end

ColorRanges=Get_ranges((flatim));
colormin=(ColorRanges(:,1)); %min of red/green/blue
colormax=(ColorRanges(:,3)); %max of red/green/blue



enhanceim=0*flatim;
switch enhanceoption
    case 'FlatLift'
        enhanceim=flatim;  
    case 'MaxContrast' 
        for jj=1:dd  
            enhanceim(:,:,jj)=0+255*(flatim(:,:,jj)-colormin(jj))/(colormax(jj)-colormin(jj)); 
        end    
    case 'DarkEdges'; 
        for jj=1:dd , 
            enhanceim(:,:,jj)=255*(localwgt-0.5)+300*(flatim(:,:,jj)-colormin(jj))/(colormax(jj)-colormin(jj)); 
        end    
end

%get bulk histogram
%get edge histogram

%check format
%load_format(DB_info)
%likely_BW
%likely_Whitedges
%likely_too_dark



im_paper = uint8(round(im_paper - 1)); 
outim = uint8(round(outim - 1)); 
enhanceim = uint8(round(enhanceim - 1)); 

if nargin < 5
    figure(2); 
        subplot(3,1,1); imshow(uint8(round(loadim - 1))); shading flat;
        subplot(3,1,2); imshow(im_paper); shading flat;
        subplot(3,1,3); imshow(enhanceim); shading flat
end

dum=1;

function ColorRanges=Get_ranges(outim);
[~,~,dd]=size(outim);
ColorRanges=zeros(dd,4);
for jj=1:dd
    CC=(outim(:,:,jj)+1);
    ColorRanges(jj,:)=[min(CC(:)) median(CC(:)) max(CC(:)) 4*std(CC(:))];
    %lo med hi 95%
end
