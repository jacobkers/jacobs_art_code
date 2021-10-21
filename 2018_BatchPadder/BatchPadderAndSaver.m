function BatchPadderAndSaver;
% 'Use this section for a Quicksheet'
%------------------------------------------------------------------
    %This functionperforms an user-chosen action on a directory of files
    %and saves the result in a nested directory
% 'End of Quicksheet section'

ActionName='Padded';
%inp='D:\jkerssemakers\My Documents\JK Art Recent\Art_Matlab And Templates\2013 BatchFileCropper\Cropped\';
inp='D:\jkerssemakers\My Documents\JK Art Recent\2017_05 Scillies\Works\NieuweFotosKaartjes\';
inp='D:\jkerssemakers\My Documents\JK Art Recent\2017_11_18 MuseumKatwijk\PostcardSelection\';
inp='C:\Users\jkerssemakers\Dropbox\JK Art_recent\2020_11_22 Zutphen Bolwerck\Werken_Jacob_losseschetsjes\';
inp='C:\Users\jkerssemakers\Dropbox\JK Art_recent\2021_ArtDataBaseWebsite\DataBase_New2Upload\to pad\';
%inp='C:\Users\jkerssemakers\Dropbox\JK_Art_archive\Art_Projects 2020 and before\2019_11_15 Cill Rialaig\Quicknotes\';


inp=uigetdir('C:\Users\jkerssemakers\Dropbox\JK_Art_recent\2021_ArtDataBaseWebsite\DataBase_New2Upload\'); inp=[inp '\']; 
% inp='C:\Users\jkerssemakers\Dropbox\JK Art_recent\2020_Selected_Works\';
% inp='C:\Users\jkerssemakers\Dropbox\JK Art_recent\2020_Selected_Works\';
% inp='C:\Users\jkerssemakers\Dropbox\JK Art_recent\2020_12 Paola Anthony\schetsjes\';
otp=strcat(inp,ActionName,'\');

codepth=pwd;
cd(inp);
names=dir('*.jpg')
if isdir(ActionName), rmdir(ActionName,'s'); end
mkdir(ActionName);
cd(codepth);


for ii=1:length(names)
%main --------------------------
    FileName=names(ii).name;
    im=imread(strcat(inp,FileName));
    switch ActionName
        case 'NoChange'
            outim=im;
        case 'Padded'
            outim=Pad_Edges(im);
    end
    otn=strcat(otp,FileName(1:end-4),'_',ActionName,'.jpg');
    otn=strcat(otp,FileName);
    imwrite(outim,otn, 'jpg');    
    ii,  length(names);
end

% 
% for i=1:rgb
% 	outbuf=double(im(top:bottom,left:right,i))+1;  %R/G or B image
% 	outim(:,:,i)=outbuf;
% end
% outim = uint8(round(outim - 1));

