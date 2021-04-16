
close all;
inpath='D:\jkerssemakers\My Documents\JK Art Recent\2015_10_20 FotoPrints\Projects\Movies\MoviePilot1\Matfiles\';       
inpath='D:\jkerssemakers\My Documents\JK Art Recent\2015_10_20 FotoPrints\Projects\Movies\MoviePilot2\Matfiles\';
inpath='D:\jkerssemakers\My Documents\JK Art Recent\2015_10_20 FotoPrints\Projects\Movies\MoviePilot3\Matfiles\';
inpath='D:\jkerssemakers\My Documents\JK Art Recent\2015_10_20 FotoPrints\Projects\Movies\MoviePilot4\Matfiles\';

cd(inpath);
FilNames=dir('Random Walk*.mat');
AllFiles=length(FilNames);
cd('D:\jkerssemakers\My Documents\JK Art Recent\2015_10_20 FotoPrints')

for ii=1:AllFiles
    tic
    infile=FilNames(ii).name;
    load(strcat(inpath,infile));
    ribheight=20;         %180 for full res no crash; %20 for trial
    outim=Build_picture_from_blocks(hh,ww,placelist,imstoplace,'realpics',ribheight,'MaxContrast');

    toc
end
%'realpics' 'tiles'
%'AsIs'  'MaxContrast'
