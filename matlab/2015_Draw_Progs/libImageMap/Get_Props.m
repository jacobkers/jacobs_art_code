function props=Get_Props
%this function checks image files in a directory, and collects properties
%for later use
%output: [filcode_a filcode_b w h  Av_red Av_gre Av_blu]'
%Jacob 20-1-2007 ----------------------------------
%initval.inpath='D:\Jacob\_061221Home\Art\MatLabMaterial\Resized_Done';
initval.inpath='D:\Jacob\Art_and_Frequent\200809Wackers\MatlabImageMap';
cd(initval.inpath);
PathName=initval.inpath;
names=dir('*.jpg');
props=[];
fils=length(names);
for i=1:fils
	FileName=names(i).name;         %Get a file
	im=imread(FileName);
	im=double(im)+1;
	[h,w,d]=size(im);
    Av_red=mean(mean(im(:,:,1)));
    if d>1
        Av_gre=mean(mean(im(:,:,2)));
        Av_blu=mean(mean(im(:,:,3)));
    else
        Av_gre=0;
        Av_blu=0;
    end
    hue=mean([Av_red Av_gre Av_blu]');
    aspect=ceil(100*h/w);
    filarr=double(FileName);
    filcode_a=sum(filarr);
    filcode_b=length(filarr);
    props=[props [filcode_a filcode_b w h  Av_red Av_gre Av_blu]'];
    clear im;
    msg=strcat('file ', int2str(i), ' from ',int2str(fils));, disp(msg);
end 
    cd(initval.inpath);
    dlmwrite('ImageProps.txt',props','\t');
    csvwrite('ImageProps.csv',props');