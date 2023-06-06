function BatchPadderAndSaver
% 'Use this section for a Quicksheet'
%------------------------------------------------------------------
%This function performs an user-chosen action on a directory of files
%and saves the result in a nested directory
% 'End of Quicksheet section'

%% setting up....
cur_code_pth=pwd; cd .. ; main_code_path=pwd; addpath([main_code_path '\tools']);
cd(cur_code_pth); addpath(genpath(pwd));

%%choose main standard batch
whatprocess='PaddingQuickNotes'


switch whatprocess
    case 'PaddingQuickNotes'
        ActionName='Padded';
        inp=swap_path('Dropbox\JK_Art_recent\Continuous\2038_ArtDataBaseWebsite\DataBase_New2Upload\to_pad\');
end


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

