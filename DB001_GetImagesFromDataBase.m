function A001_GetImagesFromDataBase
%This function reads my full art database for further actions
%Jacob Kers 2017

%------------------------------------------------------------------------
close all;
InPath='D:\jkerssemakers\My Documents\JK Art Recent\2016_11_16 WebsiteStuff\'
ImageSourcePath='D:\jkerssemakers\My Documents\JK Art Recent\2016_11_16 WebsiteStuff\DataBase_Works\'


[numdat,txtdat]=xlsread(strcat(InPath,'Jacob KerssemakersArtDatabase.xlsx'));
fullartlist=Scroll_ImageDirs(ImageSourcePath,'*.j*g');
fullartfilenamelist=struct2cell(fullartlist);
artnamelist=(fullartfilenamelist(2,:))';
[FF,~]=size(txtdat);

filed=txtdat(1:end,1);
to_use=find(strcmp(filed,'y'));   %entries ready to be used for site
to_use=1:FF;
LL=length(to_use);



dum=1;
filed=txtdat(to_use,2);
siteuse=txtdat(to_use,3);	
title=txtdat(to_use,4);
filename=txtdat(to_use,5);

LU=length(to_use);
notfound=0;
for ii=2:LU
    name2find=(filename(ii));    
    idx=find(strcmp(artnamelist,name2find));
    if ~isempty(idx)
        idx=idx(1);  %in case of doubles   
        %disp('file found')
    else
        disp(name2find)
        %disp('file notfound');
        notfound=notfound+1;
    end
    dum=1;
end
notfound

% technique=txtdat(2:end,4);	
% place=txtdat(2:end,4);
% length=numdat(1:end,1);	
% hght=numdat(1:end,1);		
% lanes=numdat(1:end,1);		
% date	
% main/other	
% sold	
% show	
% featured

dum=1;
 
