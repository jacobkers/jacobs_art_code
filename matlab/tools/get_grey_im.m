function grey_im = get_grey_im(im);
%get grey value

[rr,cc,dd]=size(im);
if dd>1
    im=Enhance_it_greymax(double(im));
    imR=im(:,:,1);
    imG=im(:,:,2);
    imB=im(:,:,3);
    gr1=(imB+imG+imR)/3;    
    for ii=1:dd
        grey_im(:,:,ii)=gr1;
    end
else
    grey_im=im;
end