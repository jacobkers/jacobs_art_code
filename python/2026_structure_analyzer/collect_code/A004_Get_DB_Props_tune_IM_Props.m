function A004_Get_DB_Props_tune_IM_Props(initval)
%this function checks image files in a directory, and collects properties
%for later use

%Jacob 20-1-2007/21 ----------------------------------

%add fetch_entries here
%% get detailed info from general database
[catnumbers,catstrings]=xlsread(strcat(swap_path(initval.DB_inpath),'Jacob KerssemakersArtDatabase.xlsx'));
[x_numbers,x_catstrings]=xlsread(strcat(swap_path(initval.DB_inpath),'Jacob KerssemakersExtrasDataBase.xlsx'),'Extras');
[~, ~,all_entries]=fetch_entries_book_art(catnumbers,catstrings,initval);
[~, ~,all_entries_X]=fetch_entries_book_extras(x_numbers,x_catstrings,initval);
curpath=pwd;
load([initval.outpath, 'ImageProps.mat']);
% oldformat=~exist('DirList');
% if oldformat
%     LN=length(NameList);
%     DirList=repmat([{initval.inpath}],LN,1);
%     TypeList=repmat([{'A'}],LN,1);  %all art pics
% end


%% get DB image (artwork) properties
DB_props=Collect_DB_props(NameList,TypeList, all_entries,all_entries_X);

%% set the lanes to intrinsic size
%% 1) limit #of lanes so that it fits the page
try_lanes=(DB_props.Lanes>1).*DB_props.Lanes+...        %multi-lane    
          (DB_props.Lanes==1).*(1+floor(DB_props.Height/initval.artdesign.lanelimit));%large ones 
try_lanes(try_lanes>(initval.artdesign.lanes_per_page-2))=initval.artdesign.lanes_per_page-2;

%% 2) curb the number of lanes
try_lanes=(try_lanes<=3).*try_lanes+...  %regular
    ((try_lanes>3)&(~strcmp(TypeList,'X'))).*(floor(try_lanes/2)+2)+... %multi, non-X
    ((try_lanes>3)&(strcmp(TypeList,'X'))).*try_lanes;  %multi, X

%% 3) artwork: adapt size to ranking
    enlarge= initval.artdesign.prominence(3) ;  %and above, enlarge
    half_shrink= initval.artdesign.prominence(1:2); %this range, mediocre, bring to half-size
    quartershrink=half_shrink(1); % poor, below this, quartersize (de facto invisible)
    regular=[half_shrink(1) enlarge];  %just for completeness, not used
    
    %a) non-assemblies (size-based lanes up to 2)
        %Standard with is range 6.0 to 7.999
        %good ones, not too long: expand single lane to 2 lanes
        good_sel=find(try_lanes==1 & DB_props.Prominence>=enlarge&(strcmp(TypeList,'A'))==1 & DB_props.AspectRatio<5);
        try_lanes(good_sel)=2;
        %keep range 6.0-7.9999 as is (=former 3)
        %DB_props.Prominence >= 6.0 & DB_props.Prominence<7.99
        %mediocre: max-2-lane : half-lane
        mwah_sel=find(try_lanes<=2 & DB_props.Prominence >= half_shrink(1) & DB_props.Prominence<half_shrink(2) &(strcmp(TypeList,'A'))==1);
        try_lanes(mwah_sel)=0.5*try_lanes(mwah_sel);
        %poor: quarter-lane max-2-lane : half-lane
        bah_sel=find(try_lanes<=2 &  DB_props.Prominence<quartershrink&(strcmp(TypeList,'A'))==1);
        try_lanes(bah_sel)=0.25*try_lanes(bah_sel);
        
    %b) multi-lanes (>2) get their own shrinkage treatment: only the good
    %ones are NOT shrunk
        %mediocre: 
        multi_mwah_sel=find(try_lanes> 2 & DB_props.Prominence >= half_shrink(1) & DB_props.Prominence < enlarge &(strcmp(TypeList,'A'))==1);
        try_lanes(multi_mwah_sel)=2;
        %poor:
        multi_bah_sel=find(try_lanes > 2 & DB_props.Prominence <  half_shrink(1) & (strcmp(TypeList,'A'))==1);
        try_lanes(multi_bah_sel)=1;

%% locations: shrink those for mwah&bah_artwork to quartersize
shrink_art_sel=sort([mwah_sel; bah_sel; multi_mwah_sel; multi_bah_sel]); 
[try_lanes, N_cor]=shrink_art_sel_related(try_lanes, shrink_art_sel, NameList,TypeList, 'L');
        

%% finalizing
%rounding off multi_lanes 
sel=find(try_lanes>1);
try_lanes(sel)=round(try_lanes(sel));
DB_props.Lanes_to_cover=try_lanes; %limit             




%% set up image field size and properties  
IM_field=Get_Image_Field_Props(IM_props,DB_props,initval,OtherLists);
save([initval.outpath 'ImageProps.mat'],'NameList','IM_props','IM_field','DB_props','-append');
%save([initval.outpath 'ImageProps.mat'],'NameList','IM_field','DB_props','-append');
disp('DB_done');

function DB_props=Collect_DB_props(names,types,all_entries,all_entries_X);
   fils=length(names);
   all_entries = rmfield(all_entries,'TypesAvailable');
   all_entries = rmfield(all_entries,'Statustypes');
   entryfields=fieldnames(all_entries);
   LE=length(entryfields);
   for ii=1:fils
        nme=names{ii};
        type=types{ii};       
        switch type
            case 'A' %art image; fetch all fields
                idx=find(strcmp(all_entries.FileNames,nme));  
                if length(idx)>1
                    dum=1;
                end
                for fi=1:LE
                    DB_props.(entryfields{fi})(ii,1)=all_entries.(entryfields{fi})(idx);
                end
                dum=1;
            case 'L' %location image, for now, empty fields mimicking real format
                for fi=1:LE
                    if iscell(all_entries.(entryfields{fi})(1))
                        DB_props.(entryfields{fi})(ii,1)=[{'No_field'}];
                    else
                        DB_props.(entryfields{fi})(ii,1)=0;
                    end
                end
                DB_props.Lanes(ii)=2;
            case 'X' %extra info ('project') image;  %create empty fields  
                for fi=1:LE  %buildfake fields                
                   if iscell(all_entries.(entryfields{fi})(1))
                        DB_props.(entryfields{fi})(ii,1)=[{'No_field'}];
                    else
                        DB_props.(entryfields{fi})(ii,1)=0;
                   end
                end
                DB_props.Lanes(ii)= 3; %default
                DB_props.Place(ii)= {'Studio'}; %default
                idx2=find(strcmp(all_entries_X.FileNames,nme)); 
                if ~isempty(idx2)  %exists in excel;
                    DB_props.Lanes(ii)=all_entries_X.Lanes(idx2);
                end
            case 'D' %extra decorations;  %create empty fields  
                for fi=1:LE
                    if iscell(all_entries.(entryfields{fi})(1))
                        DB_props.(entryfields{fi})(ii,1)=[{'No_field'}];
                    else
                        DB_props.(entryfields{fi})(ii,1)=0;
                    end
                end
                DB_props.Lanes(ii)=1;
                DB_props.Place(ii)= {'Studio'}; %default
        end            
   end 
dum=1;
 