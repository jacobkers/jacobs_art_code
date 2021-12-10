function enhanceim=Enhance_it_greymax(im)
%get max contrast
[~,~,dd]=size(im);
ColorRanges=Get_ranges((im));
colormin=min(ColorRanges(:,1)); %min of red/green/blue
colormax=max(ColorRanges(:,3)); %max of red/green/blue
enhanceim=0*im;
for jj=1:dd , 
    enhanceim(:,:,jj)=0+255*(im(:,:,jj)-colormin)/(colormax-colormin); 
end    

im = uint8(round(im - 1)); 
enhanceim = uint8(round(enhanceim - 1)); 

function ColorRanges=Get_ranges(outim);
[~,~,dd]=size(outim);
ColorRanges=zeros(dd,4);
for jj=1:dd
    CC=(outim(:,:,jj)+1);
    ColorRanges(jj,:)=[min(CC(:)) median(CC(:)) max(CC(:)) 4*std(CC(:))];
    %lo med hi 95%
end
