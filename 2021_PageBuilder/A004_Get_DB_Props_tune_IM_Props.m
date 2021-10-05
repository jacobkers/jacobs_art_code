function A004_Get_DB_Props_tune_IM_Props(initval)
%this function checks image files in a directory, and collects properties
%for later use

%Jacob 20-1-2007/21 ----------------------------------

%add fetch_entries here
%% get detailed info from general database
[catnumbers,catstrings]=xlsread(strcat(swap_path(initval.DB_inpath),'Jacob KerssemakersArtDatabase.xlsx'));
[~, ~,all_entries]=fetch_entries(catnumbers,catstrings);
curpath=pwd;
load([initval.outpath, 'ImageProps.mat']);
oldformat=~exist('DirList');
if oldformat
    LN=length(NameList);
    DirList=repmat([{initval.inpath}],LN,1);
    TypeList=repmat([{'A'}],LN,1);  %all art pics
end


%% get DB image properties
DB_props=Collect_DB_props(NameList,TypeList, all_entries);

%limit #of lanes so that it fits the page
try_lanes=(DB_props.Lanes>1).*DB_props.Lanes+...        %multi-lane    
          (DB_props.Lanes==1).*(1+floor(DB_props.Height/initval.lanelimit));%large ones 
try_lanes(try_lanes>(initval.cat_presetlanes-2))=initval.cat_presetlanes-2;
DB_props.Lanes_to_cover=try_lanes; %limit              


%% adapt non-DB 'IM' properties
%esquence adapts affective image size to that with number label included. 
%Apply this change after setting placement order list and just before placement to get the definite index numbers
IM_props=Adapt_labeled_artimage_sizes(IM_props,DB_props,initval);


ADAPT THIS SO IT IS ONLY DONE ONCE
save([initval.outpath 'ImageProps.mat'],'NameList','IM_props','DB_props','-append');
disp('DB_done');

function DB_props=Collect_DB_props(names,types,all_entries);
   fils=length(names);
   all_entries = rmfield(all_entries,'TypesAvailable');
   all_entries = rmfield(all_entries,'Statustypes');
   entryfields=fieldnames(all_entries);
   LE=length(entryfields)
   for ii=1:fils
        nme=names{ii};
        type=types{ii};       
        switch type
            case 'A' %art image; fetch all fields
                idx=find(strcmp(all_entries.FileNames,nme));               
                for fi=1:LE
                    DB_props.(entryfields{fi})(ii,1)=all_entries.(entryfields{fi})(idx);
                end
                dum=1;
            case 'L' %location image, for now, empty fields
                for fi=1:LE
                    if iscell(all_entries.(entryfields{fi})(1))
                        DB_props.(entryfields{fi})(ii,1)=[{''}];
                    else
                        DB_props.(entryfields{fi})(ii,1)=0;
                    end
                end
                DB_props.Lanes(ii)=2;
            case 'X' %extra info ('project') image;  %create empty fields 
                for fi=1:LE
                   if iscell(all_entries.(entryfields{fi})(1))
                        DB_props.(entryfields{fi})(ii,1)=[{''}];
                    else
                        DB_props.(entryfields{fi})(ii,1)=0;
                    end
                end
                DB_props.Lanes(ii)=2;
        end            
   end 
dum=1;
 