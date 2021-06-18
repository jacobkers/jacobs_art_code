function DirName_out=Check_enhanced_version(DirName_in, FileName, initval);
%this function looks if this file has an enhanced version available. If so,
%the path is replaced by the one containing it.
%Jacob21
outpathfilname=strcat(initval.inpath_enh,FileName);
if isfile(outpathfilname)
    DirName_out=initval.inpath_enh;
else
     DirName_out=DirName_in;
end
    