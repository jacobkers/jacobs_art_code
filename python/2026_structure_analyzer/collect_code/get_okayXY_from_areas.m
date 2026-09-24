function ok_sel=get_okayXY_from_areas(random_XX_realpix,random_YY_realpix,forbidden_im)
%coordinates in, work in image
if nargin<1
        %build an forbidden_im:
    nme='canvas_Card_V0.1.0.tif';
    pth='C:\Users\jkerssemakers\Dropbox\JK_Art_recent\Continuous\matlab_art_output\2021_Verhalen\';
    im1_3D=imread([pth nme]);
    im1_2D=sum(im1_3D,3); 
    [rr,cc]=size(im1_2D);
    %find(canvas_norm>0&canvas_norm<0.5);    
    block_im=1.0*(im1_2D<max(im1_2D(:)));  %all borders
    %im1=1.0*(im1_2D<0.5*max(im1_2D(:)));  %hard borders
    try_im=ones(50,300);      
    pixperlane=300;     
    forbidden_im=conv2(block_im,try_im,'same');
    forbidden_im=1.0*imfill(forbidden_im);
    %translates the random walk coordinates, 
    %which are typically in lane units, to image coordinates
    random_XX_realpix=cc/2+pixperlane/10*cumsum(randn(100000,1));
    random_YY_realpix=rr/2+pixperlane/10*cumsum(randn(100000,1)); 
end
    ok_sel=1*random_XX_realpix+1;
    [rr,cc]=size(forbidden_im);
    %crop it:
    sel_inside_edges=find((random_XX_realpix>1&random_XX_realpix<cc)&(random_YY_realpix>1&random_YY_realpix<rr));    
    off_edges=find((random_XX_realpix<1|random_XX_realpix>cc)&(random_YY_realpix<1|random_YY_realpix>rr));
    ok_sel(off_edges)=0;
    %translate to single array_coordinate:
    image_idx=round(random_YY_realpix)+rr*round(random_XX_realpix-1);   
    %check:
    insides=image_idx(sel_inside_edges);
    sub_sel=find(forbidden_im(insides)~=0);
    to_block=sel_inside_edges(sub_sel);
    ok_sel(to_block)=0;

if   nargin<1
    close all;
    imshow(forbidden_im); hold on;
    plot(random_XX_realpix(to_block),random_YY_realpix(to_block), 'ro-');
end
dum=1;
