function [TxtFileName,PathName,tx]=Get_fileTxt(initval);
%reads textfile in string-array tx
%Jacob 2-2-2007


cd(initval.inpath);
[TxtFileName,PathName] = uigetfile('*.txt','Select the directory and file');
cd(PathName);
fid = fopen(TxtFileName, 'rt');
tx=[];
while feof(fid) == 0,    tx = [tx strcat([fgetl(fid)])'] , end
fclose(fid); 
tx=tx';

