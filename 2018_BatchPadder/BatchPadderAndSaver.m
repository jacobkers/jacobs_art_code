function BatchPadderAndSaver;
% 'Use this section for a Quicksheet'
%------------------------------------------------------------------
    %This functionperforms an user-chosen action on a directory of files
    %and saves the result in a nested directory
% 'End of Quicksheet section'

ActionName='Padded';
%inp=uigetdir('C:\Users\jkerssemakers\Dropbox\JK_Art_recent\2021_ArtDataBaseWebsite\DataBase_New2Upload\'); inp=[inp '\']; 
inp='C:\Users\jkerssemakers\Dropbox\JK Art_recent\2021_ArtDataBaseWebsite\DataBase_New2Upload\to pad\';
inp='C:\Users\jkerssemakers\Dropbox\JK_Art_recent\Continuous\matlab_art_output\2016_Filament Notes\done_cut\';
inp='C:\Users\jkerssemakers\Dropbox\JK_Art_recent\Continuous\matlab_art_output\2016_Filament Notes\done\Serie04_raw\';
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

