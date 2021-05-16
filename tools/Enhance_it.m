function enhanceim=Enhance_it(outim,xc,yc,hh,ww,enhanceoption);

if nargin <6
    close all;
    pth='D:\jkerssemakers\My Documents\JK Art Recent\2016_99 Art_Beelden\';
    nme='2017_04_28 09 Scilly Ladies Vet Race Approaching.jpg';
    ww=1000;
    hh=500;
    loadim=double(imread(strcat(pth,nme))+1);
    %outim=double(Scale_it(loadim,100,100));
    outim=loadim;
    xc=500  ;
    yc=250;
    enhanceoption='MaxContrast';
end
hh=round(hh);
ww=round(ww);
[~,~,dd]=size(outim);

%build weight factor
mw=round(ww/2); mh=round(hh/2);
[XX,YY]=meshgrid(-mw:mw,-mh:mh);
flatwgt=ones(hh,ww);
RaRa=(XX.^2+YY.^2).^0.5;
wgt=exp(-(RaRa/(0.5*mw)).^2);

localwgt=wgt(ceil(yc),ceil(xc));

ColorRanges=Get_ranges((outim));

colormin=min(ColorRanges(:,1)); %min of red/green/blue
colormax=max(ColorRanges(:,3)); %max of red/green/blue


enhanceim=0*outim;
switch enhanceoption
    case 'AsIs'
        enhanceim=outim;
    case 'BrightEdges'; 
        for jj=1:dd , 
            enhanceim(:,:,jj)=255*(1-localwgt)+255*localwgt*(outim(:,:,jj)-colormin)/(colormax-colormin); 
        end  
    case 'MaxContrast'; 
        for jj=1:dd , 
            enhanceim(:,:,jj)=0+255*(outim(:,:,jj)-colormin)/(colormax-colormin); 
        end    
    case 'DarkEdges'; 
        for jj=1:dd , 
            enhanceim(:,:,jj)=200*(localwgt-0.5)+300*(outim(:,:,jj)-colormin)/(colormax-colormin); 
        end    
end

outim = uint8(round(outim - 1)); 
enhanceim = uint8(round(enhanceim - 1)); 

if nargin < 5
    figure(1); pcolor(wgt); shading flat
    figure(2); subplot(1,2,1); imshow(outim); shading flat;
    figure(2); subplot(1,2,2); imshow(enhanceim); shading flat
end;

function ColorRanges=Get_ranges(outim);
[~,~,dd]=size(outim);
ColorRanges=zeros(dd,4);
for jj=1:dd
    CC=(outim(:,:,jj)+1);
    ColorRanges(jj,:)=[min(CC(:)) median(CC(:)) max(CC(:)) 4*std(CC(:))];
    %lo med hi 95%
end
