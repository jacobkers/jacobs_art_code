%%Shell to run the imagemapper
action.resave_renamed_files=1;
cur_code_pth=pwd;
cd ..
main_code_path=pwd;
addpath([main_code_path '\tools']);
cd(cur_code_pth);

close all;

inpath=[pwd '\input\'];
outpath=[pwd '\output\'];

%% scroll directory tree
fullartlist=Scroll_ImageDirs(inpath,'*.j*g');
fullartfilenamelist=struct2cell(fullartlist);
artnamelist=fullartfilenamelist(2,:)';
[FF,~]=size(artnamelist);

dum=1;
cnt=0;



for ii=1:FF
    close all;
    FileName=fullartlist(ii).filname;
    initval=Get_Init(FileName);
    FullDirName=fullartlist(ii).dirname;
    disp([num2str(ii),':', FileName]);
    im=imread(strcat(FullDirName,'\',FileName));
    %run imagemapper
    [outim,N]=ImageMapperStandalone(im,initval);
    outim=Enhance_it_greymax(double(outim));
    %save:
    suffix=strfind(FileName,'.');
    outname=[FileName(1:suffix-1),'N',num2str(N),'_moz3.jpg'];
    target=strcat(outpath,outname); 
          imwrite( outim, target,'jpg');
end