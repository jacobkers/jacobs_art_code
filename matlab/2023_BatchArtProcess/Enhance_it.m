function enhanceim=Enhance_it(outim,yc,xc,hh,ww,enhanceoption);
% 'Use this section for a Quicksheet'
%------------------------------------------------------------------
    %This function enhances an image with a few simple options
% 'End of Quicksheet section'

hh=round(hh);
ww=round(ww);

%build weight factor
mw=round(ww/2); mh=round(hh/2);
[XX,YY]=meshgrid(-mw:mw,-mh:mh);
flatwgt=ones(hh,ww);
RaRa=(XX.^2+YY.^2).^0.5;
wgt=exp(-(RaRa/(0.5*mw)).^2);
localwgt=wgt(round(yc),round(xc));
outim_smz=matrix_blur_jk(outim,5);
ColorRanges=Get_ranges(outim_smz);
colormin=min(ColorRanges(:,1)); %min of red/green/blue
colormax=max(ColorRanges(:,3)); %max of red/green/blue


enhanceim=0*outim;
[rr,cc,dd]=size(outim);
switch enhanceoption
    case 'AsIs'
        enhanceim=outim;
    case 'BrightEdges'; %lift each channel until edge is bright
        for jj=1:dd , 
            enhanceim(:,:,jj)=255*(1-localwgt)+255*localwgt*(outim(:,:,jj)-colormin)/(colormax-colormin); 
        end  
    case 'WhiteEdges'; %lift each channel until edge is white
        for jj=1:dd              
            whitelimit=1.0;
            plane=255*(outim(:,:,jj)-colormin)/(colormax-colormin);  
            edge_value=Get_edge_color(plane,whitelimit);
            enhanceim(:,:,jj)=plane-edge_value+255;
        end  
    case 'MaxContrast'; 
        for jj=1:dd 
            pushdarklow=1.0;  %>1 is pushing more
            colormin_adapt=round(pushdarklow*colormin);
            enhanceim(:,:,jj)=0+255*(outim(:,:,jj)-colormin_adapt)/(colormax-colormin_adapt); 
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
[rr,cc,dd]=size(outim);
ColorRanges=zeros(dd,4);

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