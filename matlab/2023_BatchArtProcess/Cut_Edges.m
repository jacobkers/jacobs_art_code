function outim=Cut_Edges(in_im, edg)
[rr,cc,dd]=size(in_im);
for ii=1:dd       
    chan_im=double((flipud(in_im(:,:,ii))));
    chan_im_cut=chan_im(edg+1:rr-edg,edg+1:cc-edg);
    [rrc,ccc]=size(chan_im_cut);
    if ii==1 
        outim=zeros(rrc,ccc,dd);
    end
    outim(:,:,ii)=chan_im_cut;
end
outim =flipud(outim);
outim = uint8(round(outim - 1));

dum=1;