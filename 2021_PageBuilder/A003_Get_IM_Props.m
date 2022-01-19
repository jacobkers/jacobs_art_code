function A003_Get_IM_Props(initval)
%this function checks image files in a directory, and collects properties
%for later use
%output: [filcode_a filcode_b w h  Av_red Av_gre Av_blu]'
%output: [idx filcode_a filcode_b #lanes width height Av_red Av_gre Av_blu aspectratios selector ]'
%Jacob 20-1-2007/21 ----------------------------------

load([initval.outpath, 'ImageProps.mat']);
alldata=load([initval.inpath, 'ImageProps_all.mat']);

%'names' is the list as it came from the catalogue
%'proplist' is associated image properties
fils=min([initval.shortset length(NameList)]);
NameList=NameList(1:fils);
DirList=DirList(1:fils);
TypeList=TypeList(1:fils);
  
%% get non-DB 'IM' properties
for imno=1:fils
    msg=strcat('file ', int2str(imno), ' from ',int2str(fils)); 
    %disp(msg); pause(0.2);
    FileName=NameList{imno};         %Get file&dir
    DirName=swap_path(DirList{imno});
    DirName1=Check_enhanced_version(DirName,FileName, initval);
    %Now, either re-load existing prperties or re-measure them for this
    %catalogue:
    idx=find(strcmp(FileName,alldata.IM_props.names));
    if isempty(idx) %proceed to loading  
        disp(msg); pause(0.2);
        im=double(imread([DirName1, '\',FileName]));
        [hh,ww,dd]=size(im);
        Av_red=mean(mean(im(:,:,1)));
        Lo_red=min(min(im(:,:,1)));
        Hi_red=max(max(im(:,:,1)));
        if dd>1
            Av_gre=mean(mean(im(:,:,2)));
            Lo_gre=min(min(im(:,:,2)));
            Hi_gre=max(max(im(:,:,2)));
            Av_blu=mean(mean(im(:,:,3)));
            Lo_blu=min(min(im(:,:,3)));
            Hi_blu=max(max(im(:,:,3)));
        else
            Av_gre=Av_red; Lo_gre=Lo_red; Hi_gre=Hi_red;
            Av_blu=Av_red; Lo_blu=Lo_red; Hi_blu=Hi_red;
        end
        hue=mean([Av_red Av_gre Av_blu]'); 
        IM_props.names(imno,1)={FileName};
        IM_props.dirs(imno,1)={DirName1};
        IM_props.cat_index(imno,1)=imno;
        IM_props.widths(imno,1)=ww;
        IM_props.heights(imno,1)=hh;
        IM_props.aspectratios(imno,1)=ww/hh;

        IM_props.Red(imno,1)=Av_red;
        IM_props.Blue(imno,1)=Av_blu;
        IM_props.Green(imno,1)=Av_gre;   
        IM_props.Hue(imno,1)=hue;
        IM_props.Red_Lo(imno,1)=Lo_red;
        IM_props.Green_Lo(imno,1)=Lo_gre;
        IM_props.Blue_Lo(imno,1)=Lo_blu;
        IM_props.Red_Hi(imno,1)=Hi_red; 
        IM_props.Green_Hi(imno,1)=Hi_gre;
        IM_props.Blue_Hi(imno,1)=Hi_blu;   
        clear im;
    else
        if imno==1
            IM_props=structAdapt(alldata.IM_props, idx); 
        else
            thisIM_props=structAdapt(alldata.IM_props, idx); 
            IM_props=structConcat(IM_props,thisIM_props);
        end
        dum=1;
    end
end

%add full columns
IM_props.names=NameList;  %name image
IM_props.dirs=DirList;    %directory to find it
IM_props.types=TypeList;  %type: art, location or extra
if exist('OtherLists')
    IM_props.chapter_numbers=OtherLists.chapter_numbers(1:fils);  %index of related story
    IM_props.paragraph_numbers=OtherLists.paragraph_numbers(1:fils);  %index of related story
    IM_props.paragraph_titles=OtherLists.paragraph_titles(1:fils);  %index of related story
    IM_props.hasboxstory=OtherLists.hasboxstory(1:fils);  %index of related story
end  


save([initval.outpath 'ImageProps.mat'],'IM_props', '-append');
dt = datestr(now, 'yyyy_mm_dd');
timestamp=datestr(now, 'HHMMSS');
%copy for backup 
save([initval.outpath 'ImageProps_backup_',num2str(fils) ,'ims_date',timestamp, '.mat'],'NameList','IM_props','dt'); 
disp('IM_done');
   


    



