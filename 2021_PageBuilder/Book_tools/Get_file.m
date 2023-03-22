function [FileName,PathName,im]=Get_file(initval) 
%This function allows to select an image file
    cd(initval.inpath);
	[FileName,PathName] = uigetfile('*.jpg','Select the directory and file');
	cd(PathName);
    im=imread(FileName);
    
    