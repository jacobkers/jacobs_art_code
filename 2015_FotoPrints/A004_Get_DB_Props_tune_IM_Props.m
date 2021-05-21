function A004_Get_DB_Props_tune_IM_Props(initval)
%this function checks image files in a directory, and collects properties
%for later use

%Jacob 20-1-2007/21 ----------------------------------

%add fetch_entries here
%% get detailed info from general database
[catnumbers,catstrings]=xlsread(strcat(initval.DB_inpath,'Jacob KerssemakersArtDatabase.xlsx'));
[~, ~,all_entries]=fetch_entries(catnumbers,catstrings);
curpath=pwd;
load([initval.outpath, 'ImageProps.mat'],'NameList','IM_props');

%'names' is the list as it came from the catalogue
%'proplist' is associated image properties
fils=min([initval.shortset length(NameList)]);
NameList=NameList(1:fils);


%% get DB image properties
DB_props=Collect_DB_props(NameList,all_entries);
try_lanes=(DB_props.lanes>1).*DB_props.lanes+...        %multi-lane    
          (DB_props.lanes==1).*(1+floor(DB_props.Height/initval.lanelimit));%large ones 
try_lanes(try_lanes>(initval.cat_presetlanes-2))=initval.cat_presetlanes-2;
DB_props.lanes_to_cover=try_lanes; %limit              
                                           
%% adapt non-DB 'IM' properties
%esquence adapts affective image size to that with number label included. 
%Apply this change after setting placement order list and just before placement to get the definite index numbers

IM_props=Adapt_labeled_artimage_sizes(IM_props,DB_props,initval);


save([initval.outpath 'ImageProps.mat'],'NameList','IM_props','DB_props','-append');
disp('DB_done');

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
        DB_props.Material(ii,1)=all_entries.Material(idx);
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
 case 'Zutphen',   row_candidates=find(strcmp(entries.Place,'Zutphen'));
 case 'Ierland',   row_candidates=find(strcmp(entries.Place,'Ireland')); 
 case 'Kenia',     row_candidates=find(strcmp(entries.Place,'Kenia'));
 case 'Quicknotes',row_candidates=find(strcmp(entries.Type,'quicknotes'));
 case 'Katwijk',   row_candidates=find(strcmp(entries.Place,'Katwijk'));
 case 'All',       row_candidates=(1:length(entries.Place))';
 case 'ManualDir',    row_candidates=(1:length(entries.Place))';
 end
NameList=entries.FileNames(row_candidates);

 

    



