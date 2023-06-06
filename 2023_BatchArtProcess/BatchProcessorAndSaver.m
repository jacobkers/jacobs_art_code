function BatchProcessorAndSaver
% 'Use this section for a Quicksheet'
%------------------------------------------------------------------
%This function performs an user-chosen action on a directory of files
%and saves the result in a nested directory
% 'End of Quicksheet section'

%% setting up....
cur_code_pth=pwd; cd .. ; main_code_path=pwd; addpath([main_code_path '\tools']);
cd(cur_code_pth); addpath(genpath(pwd));
inp=swap_path('Dropbox\JK_Art_recent\Continuous\2038_ArtDataBaseWebsite\DataBase_New2Upload\to_change\');

whatprocess='padding_quicknotes';
%whatprocess='empty_test';

%%choose main standard batch
switch whatprocess
    case 'empty_test'
        ActionLabel='no_change';
    case 'padding_quicknotes'
        ActionLabel='padded';
 end


otp=strcat(inp,ActionLabel,'\');
codepth=pwd;
cd(inp);
names=dir('*.jpg')
if isdir(ActionLabel), rmdir(ActionLabel,'s'); end
mkdir(ActionLabel);
cd(codepth);


for ii=1:length(names)
%main --------------------------
    FileName=names(ii).name;
    in_im=imread(strcat(inp,FileName));
    switch ActionLabel
        case 'no_change'
            outim=in_im;
        case 'padded'
            outim=Pad_Edges(in_im);
    end
    otn=strcat(otp,FileName(1:end-4),'_',ActionLabel,'.jpg');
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

