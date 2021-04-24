function A000_Get_Props(initval)
%this function checks image files in a directory, and collects properties
%for later use
%output: [filcode_a filcode_b w h  Av_red Av_gre Av_blu]'
%output: [idx filcode_a filcode_b #lanes width height Av_red Av_gre Av_blu aspectratios selector ]'

%Jacob 20-1-2007/21 ----------------------------------

%add fetch_entries here
%% get detailed info from general database
[catnumbers,catstrings]=xlsread(strcat(initval.DB_inpath,'Jacob KerssemakersArtDatabase.xlsx'));
[~, ~,all_entries]=fetch_entries(catnumbers,catstrings);

%two options to get the names:
cur_code_pth=pwd; 
if strcmp(initval.catalogue, 'Manual')   %raw mode: read all in buffer dir    
    cd(initval.inpath);  %go to image directory
    names_struct=dir('*.*g');
    NameList=cell(length(names_struct),1);
    for nmi=1:length(names_struct)
        NameList{nmi,1}=names_struct(nmi).name;
    end
    cd(cur_code_pth);
else %use DB
    NameList=getCatalogue(initval.catalogue,all_entries);
end

%'names' is the list as it came from the catalogue
%'proplist' is associated image properties
fils=min([initval.shortset length(NameList)]);
NameList=NameList(1:fils);

%% get DB image properties
DB_props=Collect_DB_props(NameList,all_entries);
IM_props.lanes=DB_props.lanes;
IM_props.names=NameList;

IM_props.lanes_to_cover=(IM_props.lanes>1).*IM_props.lanes+...        %multi-lane
                   (IM_props.lanes==1).*(1+floor(DB_props.Height/initval.lanelimit));%large ones
 
%% get non-DB 'image' properties
for imno=1:fils
    FileName=NameList{imno};         %Get file&dir
    DirName=initval.inpath;       
    NameList{imno}=FileName;
    im=imread([DirName, '/', FileName]);
    if initval.use_numbers
        [h0,~,~]=size(im);
        extrainfo.wasitsold=0;
        im= Build_CombiIm(imno, im,h0, IM_props.lanes_to_cover(imno),extrainfo);
    end
    im=double(im)+1;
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
 
    IM_props.widths(imno,1)=ww;
    IM_props.heights(imno,1)=hh;
    IM_props.Red(imno,1)=Av_red;
    IM_props.Blue(imno,1)=Av_blu;
    IM_props.Green(imno,1)=Av_gre;
    IM_props.aspectratios(imno,1)=ww/hh;
    IM_props.Hue(imno,1)=hue;
    IM_props.Red_Lo(imno,1)=Lo_red;
    IM_props.Green_Lo(imno,1)=Lo_gre;
    IM_props.Blue_Lo(imno,1)=Lo_blu;
    IM_props.Red_Hi(imno,1)=Hi_red; 
    IM_props.Green_Hi(imno,1)=Hi_gre;
    IM_props.Blue_Hi(imno,1)=Hi_blu;
    
    clear im;
    msg=strcat('file ', int2str(imno), ' from ',int2str(fils)); disp(msg);
end




cd(initval.outpath);
save('ImageProps.mat','NameList','IM_props','DB_props');
dt = datestr(now, 'yyyy_mm_dd');
timestamp=datestr(now, 'HHMMSS');
%copy for backup 
save(['ImageProps_backup_',num2str(fils) ,'ims_date',timestamp, '.mat'],'NameList','IM_props','DB_props');
cd(cur_code_pth); 
disp('done');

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
    
function NameList=getCatalogue(catname,entries)
 switch catname
 case 'All',row_candidate=1;
 case 'Zutphen',   row_candidates=find(strcmp(entries.Place,'Zutphen'));
 case 'Ierland',   row_candidates=find(strcmp(entries.Place,'Ireland')); 
 case 'Kenia',     row_candidates=find(strcmp(entries.Place,'Kenia'));
 case 'Quicknotes',row_candidates=find(strcmp(entries.Type,'quicknotes')); 
 end
NameList=entries.FileNames(row_candidates);
dum=1;
 

    



