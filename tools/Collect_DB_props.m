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