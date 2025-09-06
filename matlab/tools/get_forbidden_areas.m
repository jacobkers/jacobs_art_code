function forbidden_im=get_forbidden_areas(im1,im2)
%two images in, convolve
if nargin <2
    close all;
    nme='canvas_Card_V0.1.0.tif';
    pth='C:\Users\jkerssemakers\Dropbox\JK_Art_recent\Continuous\matlab_art_output\2021_Verhalen\';
    im1_3D=imread([pth nme]);
    im1_2D=sum(im1_3D,3);
    im1=1.0*(im1_2D<max(im1_2D(:)));  %hard borders
    im2=ones(100,800);    
end
forbidden_im=conv2(im1,im2,'same');
forbidden_im=imfill(forbidden_im);
if nargin<1
    close all;
    imshow(forbidden_im);
end
