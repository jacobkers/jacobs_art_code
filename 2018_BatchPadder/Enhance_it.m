function enhanceim=Enhance_it(outim,yc,xc,hh,ww,enhanceoption);
% 'Use this section for a Quicksheet'
%------------------------------------------------------------------
    %This function enhances an image with a few simple options
% 'End of Quicksheet section'

if nargin <6
    close all;
    pth='D:\jkerssemakers\My Documents\JK Art Recent\2016_99 Art_Beelden\';
    nme='2017_04_28 09 Scilly Ladies Vet Race Approaching.jpg';
    ww=1000;
    hh=500;
    loadim=imread(strcat(pth,nme))+1;
    %outim=double(Scale_it(loadim,100,100));
    outim=double(loadim);
    xc=500  ;
    yc=250;
    enhanceoption='MaxContrast';
end

hh=round(hh);
ww=round(ww);


%build weight factor
mw=round(ww/2); mh=round(hh/2);
[XX,YY]=meshgrid(-mw:mw,-mh:mh);
flatwgt=ones(hh,ww);
RaRa=(XX.^2+YY.^2).^0.5;
wgt=exp(-(RaRa/(0.5*mw)).^2);

localwgt=wgt(round(yc),round(xc));

ColorRanges=Get_ranges(outim);

colormin=min(ColorRanges(:,1)); %min of red/green/blue
colormax=max(ColorRanges(:,3)); %max of red/green/blue


enhanceim=0*outim;
[rr,cc,dd]=size(outim);
switch enhanceoption
    case 'AsIs'
        enhanceim=outim;
    case 'BrightEdges'; 
        for jj=1:dd , 
            enhanceim(:,:,jj)=255*(1-localwgt)+255*localwgt*(outim(:,:,jj)-colormin)/(colormax-colormin); 
        end  
    case 'WhiteEdges';
        for jj=1:dd  
            %1 lift image until edge is bright
            whitelimit=0.995;
            plane=255*(outim(:,:,jj)-colormin)/(colormax-colormin);  
            edge_value=Get_edge_color(plane,whitelimit);
            enhanceim(:,:,jj)=plane-edge_value+255;
        end  
    case 'MaxContrast'; 
        for jj=1:dd 
            pushdarklow=1.1;;
            colormin_adapt=round(pushdarklow*colormin);
            enhanceim(:,:,jj)=0+255*(outim(:,:,jj)-colormin_adapt)/(colormax-pushdarklow*colormin_adapt); 
        end    
    case 'DarkEdges'; 
        for jj=1:dd , 
            enhanceim(:,:,jj)=200*(localwgt-0.5)+300*(outim(:,:,jj)-colormin)/(colormax-colormin); 
        end    
end



if 0 %strcmp(enhanceoption, 'WhiteEdges') %nargin < 5
    orim=uint8(round(outim - 1));
    resultim= uint8(round(enhanceim - 1)); 
    %subplot(2,2,1); pcolor(wgt); shading flat
    close all;
    subplot(1,2,1); imshow(orim); shading flat;
    subplot(1,2,2); imshow(resultim); shading flat
    [~]=ginput(1);
end;

function ColorRanges=Get_ranges(outim);
ColorRanges=zeros(3,4);
[rr,cc,dd]=size(outim);
for jj=1:dd
    CC=outim(:,:,jj);
    ColorRanges(jj,:)=[min(CC(:)) median(CC(:)) max(CC(:)) 4*std(CC(:))];
    %lo med hi 95%
end

function edge_value=Get_edge_color(plane,whitelimit);

[rr,cc]=size(plane);
top=plane(1,:);
bot=plane(rr,:);
left=plane(:,1);
right=plane(:,cc);
brightrow=sort([top bot left' right']);
val_idx=round(whitelimit*length(brightrow));  %95% and higher is white
edge_value=brightrow(val_idx);
dum=1;