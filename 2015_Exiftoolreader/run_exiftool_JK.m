% run_exiftool_demo
% Demonstration of functions
%    getexif
%    putexif
% Peter Burns, 28 May 2013
%              22 July fixed minor mistake calling putexif

clear all


pth='D:\jkerssemakers\My Documents\0JK Art Recent\2014 Art_Matlab And Programs\2015_03 Exiftoolreader\';
filnm='2015_03_19 Courchevel';


[f,p] = uigetfile(filnm);

% Read Exif data
exifdata = getexif([f,p]);
disp(exifdata)
%disp(exifdata.XPComment)
%disp(exifdata.Rating)

%dat = imread([pth,filnm]);

if 0
imagesc(dat), axis image

%
% Do processing image data here ...
% (For this demo. we save the original data)
%

[f1,p1] = uiputfile(filnmout);

% Save image with original Exif data
status = putexif(dat,[p1,f1], [p,f]);
[exifdata2, nf2] = getexif([p1,f1]);
disp(exifdata2)

end

