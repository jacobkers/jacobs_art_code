% run_exiftool_demo
% Demonstration of functions
%    getexif
%    putexif
% Peter Burns, 28 May 2013
%              22 July fixed minor mistake calling putexif

pth='D:\jkerssemakers\My Documents\0JK Art Archive\2007_08Wackers\5_Model_JoostDeBie\';
filnm=strcat(pth,'2007_00_00 Wck Vrouwenkop.jpg');
filnmout=strcat(pth,'2007_00_00 Wck Vrouwenkop_2.jpg');

[f,p] = uigetfile(filnm);

% Read Exif data
exifdata = getexif([p,f]);
disp(exifdata)

dat = imread([p,f]);
imagesc(dat), axis image

%
% Do processing image data here ...
% (For this demo. we save the original data)
%

[f1,p1] = uiputfile(filnmout);

% Save image with original Exif data
status = putexif(dat,[p1,f1], [p,f]);

% Check
[exifdata1, nf1] = getexif([p,f]);
disp(exifdata1)
[exifdata2, nf2] = getexif([p1,f1]);
disp(exifdata2)
