function ColorRanges=Get_ranges(outim);
ColorRanges=zeros(3,4);
[rr,cc,dd]=size(outim);
for jj=1:dd
    CC=outim(:,:,jj);
    ColorRanges(jj,:)=[min(CC(:)) median(CC(:)) max(CC(:)) 4*std(CC(:))];
    %lo med hi 95%
end