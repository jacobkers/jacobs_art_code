function A000_Get_Props
%this function checks image files in a directory, and collects properties
%for later use

%output: [filcode_a filcode_b w h  Av_red Av_gre Av_blu]'

%output: [idx filcode_a filcode_b #lanes width height Av_red Av_gre Av_blu aspectratios selector ]'

%Jacob 20-1-2007 ----------------------------------
initval=A002_Get_initvals;


cd(initval.inpath);
onlymultilanes=0;

names=dir('*.*g');

fils=length(names);
namelist=cell(fils,1)


    proplist=zeros(fils,18);

    for ii=1:fils
        FileName=names(ii).name;         %Get a file
        namelist{ii}=FileName;
        if ~onlymultilanes
        im=imread(FileName);
        im=double(im)+1;
        [h,w,d]=size(im);
        Av_red=mean(mean(im(:,:,1)));
        Lo_red=min(min(im(:,:,1)));
        Hi_red=max(max(im(:,:,1)));

        if d>1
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
        filarr=double(FileName);
        filcode_a=sum(filarr);
        filcode_b=length(filarr);

        proplist(ii,:)=[ii filcode_a filcode_b 1 w h  Av_red Av_gre Av_blu w/h 0 hue Lo_red Lo_gre Lo_blu Hi_red Hi_gre Hi_blu];
         
        clear im;
        msg=strcat('file ', int2str(ii), ' from ',int2str(fils));, disp(msg);
        improps.names=namelist;
    
        
    end
    improps.lanes=proplist(:,4);
    improps.widths=proplist(:,5);
    improps.heights=proplist(:,6);
    improps.aspectratios=proplist(:,10);
    improps.Red=proplist(:,7);
    improps.Red_Lo=proplist(:,13);
    improps.Red_Hi=proplist(:,16);
    improps.Green=proplist(:,8);
    improps.Green_Lo=proplist(:,14);
    improps.Green_Hi=proplist(:,17);
    improps.Blue=proplist(:,9);
    improps.Blue_Lo=proplist(:,15);
    improps.Blue_Hi=proplist(:,18);
    improps.Hue=proplist(:,12);
    end
    namelist
    
    
    if onlymultilanes  %saves time
        load('ImageProps','improps','proplist');
        
    end
    
    
    
    [proplist]=Add_Multilane_filenamecodes(proplist,namelist,initval);  
    improps.lanes=proplist(:,4);
    
 
    cd(initval.inpath);
    dlmwrite('ImageProps.txt',proplist','\t');
    save('ImageProps','improps','proplist');

function [proplist]=Add_Multilane_filenamecodes(proplist,namelist,initval);
%Add number of lanes to the multi-lane files
    [numdat,textdat]= xlsread(strcat(initval.inpath,'Multilanes.xlsx'));
     [multis,~]=size(textdat);
     sel=zeros(multis,1);
     for ii=2:multis
         multiname_txt=textdat(ii,1);
         lanes=numdat(ii,2);
          fnd =find(strcmp(multiname_txt, namelist)==1);
          if ~isempty(fnd)
              sel(ii)=fnd;
              proplist(fnd,4)=lanes;
          else
              disp('could not find');
              disp(multiname_txt);
          end
     end
     dum=1;

    



