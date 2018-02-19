function A001_GetImagesFromDataBase
%This function reads my full art database for further actions
%Jacob Kers 2017

%------------------------------------------------------------------------
close all;
InPath='D:\jkerssemakers\My Documents\JK Art Recent\2016_11_16 WebsiteStuff\'
ImageSourcePath='D:\jkerssemakers\My Documents\JK Art Recent\2016_11_16 WebsiteStuff\DataBase_Works\'

[numdat,txtdat]=xlsread(strcat(InPath,'Jacob KerssemakersArtDatabase.xlsx'));
fullartlist=Scroll_ImageDirs(ImageSourcePath,'*.jpg')
fullartfilenamelist=struct2cell(fullartlist);
artnamelist=fullartfilenamelist(2,:)';
[FF,~]=size(txtdat);

filed=txtdat(1:end,1);
to_use=find(strcmp(filed,'y'));   %entries ready to be used for site
to_use=1:FF;

LL=length(to_use)

dum=1;
filed=txtdat(to_use,2);
siteuse=txtdat(to_use,3);	
title=txtdat(to_use,4);
filenames=txtdat(to_use,5);
for ii=2:LL
    filename=char(filenames(ii));
    extensionstart=strfind(filename,'.');
    spaces_idx=find(isspace(filename));
    crp=min(find(spaces_idx>extensionstart)); 
    %filename=filename(1:spaces_idx(crp)-1);
    namestart=min(find(isletter(filename)));
    %disp(filename(1:namestart-2));
    disp(filename(namestart:end-4));
    %disp(filename);
end


 
