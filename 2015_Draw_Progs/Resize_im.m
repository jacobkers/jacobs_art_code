function outimage=Resize_im
%Jacob Kerssemakers, 6 januari 2007.
%This program is  to resize images. It uses two maxima. the image is not
%deformed so the smallest counts.

close all;
initval.inpath='D:\Jacob\_061221Home\Art\0_Website\Sketches\Boekjes\Batch';
initval.outpath=initval.inpath;
initval.hgt=500;
initval.wdt=100;

manu=1;
%main --------------------------
if manu==1;
    Resize_ManualSelect(initval);
else  %batch approach
    Resize_allFiles(initval); 
end
%-------------------------------

  

	
