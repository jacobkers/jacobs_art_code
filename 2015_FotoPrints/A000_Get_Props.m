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
[~, ~,all_entries]=fetch_entries(catnumbers,catstrings);

%two options to get the names:
cur_code_pth=pwd; 
if strcmp(initval.catalogue, 'Manual')   %raw mode: read all in buffer dir    
    cd(initval.inpath);  %go to image directory
    names_struct=dir('*.*g');
    names=cell(length(names_struct),1);
    for nmi=1:length(names_struct)
        names{nmi,1}=names_struct(nmi).name;
    end
    cd(cur_code_pth);
else %use DB
    names=getCatalogue(initval.catalogue,all_entries);
end

fils=min([initval.shortset length(names)]);
namelist=cell(fils,1);
proplist=zeros(fils,18);

%% get DB image properties
DB_props=Collect_DB_props(names,all_entries);
improps.lanes=DB_props.lanes;

%%get non-DB image properties
for imno=1:fils
    FileName=names{imno};         %Get file&dir
    DirName=initval.inpath;       
    namelist{imno}=FileName;
    im=imread([DirName, '/', FileName]);
    if initval.use_numbers
        [hh,ww,dd]=size(im);
        extrainfo.wasitsold=0;
        im= Build_CombiIm(imno, im,hh, improps.lanes(imno),extrainfo);
    end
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
    lns=improps.lanes(imno);
    proplist(imno,:)=[imno filcode_a filcode_b lns w h  Av_red Av_gre Av_blu w/h 0 hue Lo_red Lo_gre Lo_blu Hi_red Hi_gre Hi_blu];

    clear im;
    msg=strcat('file ', int2str(imno), ' from ',int2str(fils));, disp(msg);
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
    cd(initval.outpath);
    save('ImageProps','improps','proplist','DB_props');
    cd(cur_code_pth); 

function DB_props=Collect_DB_props(names,all_entries);
%Add number of lanes to the multi-lane files
   % row_candidates=find(strcmp(all_entries.Lanes,'y'));
   fils=length(names);
   for ii=1:fils
        nme=names{ii};
        idx=find(strcmp(all_entries.FileNames,nme));
        DB_props.FileIndex(ii,1)=all_entries.FileIndex(idx);
        DB_props.Subject(ii,1)=all_entries.Subject(idx);
        DB_props.Type(ii,1)=all_entries.Type(idx);
        DB_props.Place(ii,1)=all_entries.Place(idx);
        DB_props.Technique(ii,1)=all_entries.Technique(idx);
        DB_props.FileNames(ii,1)=all_entries.FileNames(idx);
        DB_props.Ranking(ii,1)=all_entries.Ranking(idx);
        DB_props.Sold(ii,1)=all_entries.Sold(idx);
        DB_props.Show(ii,1)=all_entries.Show(idx);
        DB_props.Owner(ii,1)=all_entries.Owner(idx);
        DB_props.Where(ii,1)=all_entries.Where(idx);
        DB_props.lanes(ii,1)=all_entries.Lanes(idx);
        DB_props.Price(ii,1)=all_entries.Price(idx);
        DB_props.AspectRatio(ii,1)=all_entries.AspectRatio(idx);
        DB_props.When(ii,1)=all_entries.When(idx);
        DB_props.WhenSold(ii,1)=all_entries.WhenSold(idx);
        DB_props.Status(ii,1)=all_entries.Status(idx);
        DB_props.Length(ii,1)=all_entries.Length(idx);
        DB_props.Height(ii,1)=all_entries.Height(idx);
   end 
    
function names=getCatalogue(catname,entries)
 switch catname
    case 'All'
         row_candidate=1;
      case 'Zutphen'
         row_candidates=find(strcmp(entries.Place,'Zutphen'));
    
 end
names=entries.FileNames(row_candidates);
dum=1;
 

    



