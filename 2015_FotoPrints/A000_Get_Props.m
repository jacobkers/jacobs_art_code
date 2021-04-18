function A000_Get_Props(initval)
%this function checks image files in a directory, and collects properties
%for later use
%output: [filcode_a filcode_b w h  Av_red Av_gre Av_blu]'
%output: [idx filcode_a filcode_b #lanes width height Av_red Av_gre Av_blu aspectratios selector ]'

%Jacob 20-1-2007/21 ----------------------------------

%load pagelist

%add fetch_entries here
%% get detailed info from general database
[catnumbers,catstrings]=xlsread(strcat(initval.DB_inpath,'Jacob KerssemakersArtDatabase.xlsx'));
[Headers, ~,all_entries]=fetch_entries(catnumbers,catstrings);

%two options to get the names:
%1) raw mode: read all in dir
cur_code_pth=pwd; 
cd(initval.inpath);  %go to image directory
names=dir('*.*g');
cd(cur_code_pth);

%2) to be made: follow the pagelist and look in the DB
%.........


fils=min([initval.shortset length(names)]);
namelist=cell(fils,1);
proplist=zeros(fils,18);

%% get DB image prperties
DB_props=Collect_DB_props(names,all_entries);
improps.lanes=DB_props.lanes;

%%get non-DB image properties
for ii=1:fils
    FileName=names(ii).name;         %Get file&dir
    DirName=names(ii).folder;       
    namelist{ii}=FileName;
    im=imread([DirName, '/', FileName]);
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
    lns=improps.lanes(ii);
    proplist(ii,:)=[ii filcode_a filcode_b lns w h  Av_red Av_gre Av_blu w/h 0 hue Lo_red Lo_gre Lo_blu Hi_red Hi_gre Hi_blu];

    clear im;
    msg=strcat('file ', int2str(ii), ' from ',int2str(fils));, disp(msg);
end
    improps.names=namelist;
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
    cd(initval.inpath);
    dlmwrite('ImageProps.txt',proplist','\t');
    save('ImageProps','improps','proplist','DB_props');
    cd(cur_code_pth); 

function DB_props=Collect_DB_props(names,all_entries);
%Add number of lanes to the multi-lane files
   % row_candidates=find(strcmp(all_entries.Lanes,'y'));
   fils=length(names);
   for ii=1:fils
       nme=char(names(ii).name);
       idx=find(strcmp(all_entries.FileNames,nme));
       DB_props.lanes(ii,1)=all_entries.Lanes(idx);
       dum=1;
   end 
    
function [proplist]=Add_number_of_lanes(proplist,namelist,all_entries);
%Add number of lanes to the multi-lane files
   % row_candidates=find(strcmp(all_entries.Lanes,'y'));
    row_candidates=find(all_entries.Lanes>1);
    multilane_val
    multinames_lanes
     [multis,~]=size(multinames);
        
     sel=zeros(multis,1);
     for ii=2:multis
         multiname_txt=multinames(ii,1);
         lanes=multilane_val(ii,2);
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

    



