function [Headers, colno,entries]=fetch_entries_book_art(catnumbers,catstrings, initval);

%% collect info
Headers=catstrings(1,:);
 colno.index=find(strcmp(Headers,'index')); %identify type column
 colno.type=find(strcmp(Headers,'main/other')); %identify type column 
 colno.subj=find(strcmp(Headers,'subject')); %identify type column 
 colno.place=find(strcmp(Headers,'place')); %identify type column
 colno.technique=find(strcmp(Headers,'technique')); %identify type column
 colno.material=find(strcmp(Headers,'material')); %identify type column
 colno.filename=find(strcmp(Headers,'filename')); %identify type column
 colno.ranked=find(strcmp(Headers,'ranking')); %identify type column
 colno.prominence=find(strcmp(Headers,'prominence')); %identify type column
 colno.sold=find(strcmp(Headers,'sold')); %identify type column
 colno.owner=find(strcmp(Headers,'owner')); %identify type column
 %colno.where=find(strcmp(Headers,'where')); %identify type column
 colno.date=find(strcmp(Headers,'date')); %identify type column
 colno.lanes=find(strcmp(Headers,'lanes')); %identify type column
 colno.ori_lanes=find(strcmp(Headers,'ori_lanes')); %identify type column
 colno.price=find(strcmp(Headers,'price')); %identify type column
 colno.aspectratio=find(strcmp(Headers,'aspectratio')); %identify type column
 colno.year=find(strcmp(Headers,'year')); %identify type column
 colno.year_sold=find(strcmp(Headers,'year out')); %identify type column
 colno.status=find(strcmp(Headers,'status')); %identify type column
 colno.length=find(strcmp(Headers,'length')); %identify type column
 colno.height=find(strcmp(Headers,'height')); %identify type column
 colno.easel=find(strcmp(Headers,'made with')); %identify type column
 colno.expo=find(strcmp(Headers,'use_it_expositie')); %identify type column
 
%% Specific per work: 
%specific overrides: depending on the book, works can be linked to different contexts.
%this should be specified per work
switch initval.collect.specify_context_per_work
    case 'columns_All'
        context_colname='context_code_all';
end
colno.context=find(strcmp(Headers,context_colname)); %identify type column

 
%Define some columns for selection
 entries.FileIndex=catnumbers(1:end,colno.index);
 entries.Subject=catstrings(2:end,colno.subj);
 entries.Type=catstrings(2:end,colno.type);
 entries.Place=catstrings(2:end,colno.place);
 entries.Technique=catstrings(2:end,colno.technique);
 entries.Material=catstrings(2:end,colno.material);
 entries.FileNames=catstrings(2:end,colno.filename);
 entries.Ranking=catnumbers(1:end,colno.ranked);
 entries.Prominence=catnumbers(1:end,colno.prominence);
 entries.Sold=catstrings(2:end,colno.sold);
 entries.Owner=catstrings(2:end,colno.owner);
 %entries.Where=catstrings(2:end,colno.where);
 entries.Lanes=catnumbers(1:end,colno.lanes);
 entries.Orilanes=catnumbers(1:end,colno.ori_lanes);
 entries.Price=catnumbers(1:end,colno.price);
 entries.AspectRatio=catnumbers(1:end,colno.aspectratio);
 entries.When=catnumbers(1:end,colno.year);
 entries.Date=catstrings(2:end,colno.date);
 entries.WhenSold=catnumbers(1:end,colno.year_sold);
 entries.Status=catstrings(2:end,colno.status);
 entries.Length=catnumbers(1:end,colno.length);
 entries.Height=catnumbers(1:end,colno.height);
 entries.Context=catstrings(2:end,colno.context);
 entries.Easel=catstrings(2:end,colno.easel);
 entries.Expo=catnumbers(1:end,colno.expo);

 entries.TypesAvailable=unique(entries.Type);
 entries.Statustypes=unique(entries.Status);
 
 entries=orderfields(entries);
 