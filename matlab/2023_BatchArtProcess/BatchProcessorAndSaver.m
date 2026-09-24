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
inp=swap_path('Dropbox\JK_Art_recent\2024_12_13 Bruggen Bomen\');
inp=swap_path('C:\Users\jkerssemakers\Dropbox\JK_Art_recent\2026 Aquarelcursus\praktisch\montage\');
%%choose main standard batch\');

%whatprocess='empty_test';
whatprocess='padded';
%whatprocess='cut_edges';
%whatprocess='gray_values';



otp=strcat(inp,whatprocess,'\');
codepth=pwd;
cd(inp);
names=dir('*.jpg');
if isdir(whatprocess), rmdir(whatprocess,'s'); end
mkdir(whatprocess);
cd(codepth);

for ii=1:length(names)
    FileName=names(ii).name;
    in_im=imread(strcat(inp,FileName));
    switch whatprocess
        case 'no_change'
            outim=in_im;
        case 'padded'
            outim=Pad_Edges(in_im);
        case 'gray_values'
            outim=Make_Gray(in_im);
        case 'cut_edges'
            edg=130;
            outim=Cut_Edges(in_im,edg);
    end
    otn=strcat(otp,FileName);
    imwrite(outim,otn, 'jpg');    
    ii,  length(names);
end


