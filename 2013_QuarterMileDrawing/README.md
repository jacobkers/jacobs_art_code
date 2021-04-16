QuartermileDrawing

Makes a poster-style assembly of images from my art directory

%This function creates a large mosaic of drawings (A0 style)


%it loads panorama's (long, thin drawings) one by one from a
%directory. The total surface is 110 square meter. An A4 is 20x30~600cmsq,
%meaning about 1/6 sqm per scm or 40cm/ccmA4. With for example 200 dpi
%, about 100 dots/cm the image would be 2000x3000 pixels, ok. Images are
%scaled on the same height (1 cm, 200 pixels) and pasted one by one along
%the main image. If the edge is reached, the image is pre-cropped and the
%remainder pasted on the next band. This continues until all panorama's are
%pasted. The main image starts with one band of [final width & 1band
%height]