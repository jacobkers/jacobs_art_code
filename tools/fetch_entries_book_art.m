function [Headers, colno,entries]=fetch_entries_book(catnumbers,catstrings, CatName);

%depending on the book, works can be linked to different contexts..
switch CatName
    case 'Book_Default', 
        context='context_code_default';
        context_use='context_use_default';
    case 'Book_Klad', 
        context='context_code_default';
        context_use='context_use_default';
    case 'Book_All', 
        context='context_code_all';
        context_use='context_use_all';

end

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
 colno.sold=find(strcmp(Headers,'sold')); %identify type column
 colno.owner=find(strcmp(Headers,'owner')); %identify type column
 colno.show=find(strcmp(Headers,'show')); %identify type column
 colno.where=find(strcmp(Headers,'where')); %identify type column
 colno.lanes=find(strcmp(Headers,'lanes')); %identify type column
 colno.price=find(strcmp(Headers,'price')); %identify type column
 colno.aspectratio=find(strcmp(Headers,'aspectratio')); %identify type column
 colno.year=find(strcmp(Headers,'year')); %identify type column
 colno.year_sold=find(strcmp(Headers,'year out')); %identify type column
 colno.status=find(strcmp(Headers,'status')); %identify type column
 colno.length=find(strcmp(Headers,'length')); %identify type column
 colno.height=find(strcmp(Headers,'height')); %identify type column
 colno.context=find(strcmp(Headers,context)); %identify type column
 colno.context_use=find(strcmp(Headers,context_use)); %identify type column
 colno.easel=find(strcmp(Headers,'made with')); %identify type column
 
%Define some columns for selection
 entries.FileIndex=catnumbers(1:end,colno.index);
 entries.Subject=catstrings(2:end,colno.subj);
 entries.Type=catstrings(2:end,colno.type);
 entries.Place=catstrings(2:end,colno.place);
 entries.Technique=catstrings(2:end,colno.technique);
 entries.Material=catstrings(2:end,colno.material);
 entries.FileNames=catstrings(2:end,colno.filename);
 entries.Ranking=catnumbers(1:end,colno.ranked);
 entries.Sold=catstrings(2:end,colno.sold);
 entries.Show=catstrings(2:end,colno.show);
 entries.Owner=catstrings(2:end,colno.owner);
 entries.Where=catstrings(2:end,colno.where);
 entries.Lanes=catnumbers(1:end,colno.lanes);
 entries.Price=catnumbers(1:end,colno.price);
 entries.AspectRatio=catnumbers(1:end,colno.aspectratio);
 entries.When=catnumbers(1:end,colno.year);
 entries.WhenSold=catnumbers(1:end,colno.year_sold);
 entries.Status=catstrings(2:end,colno.status);
 entries.Length=catnumbers(1:end,colno.length);
 entries.Height=catnumbers(1:end,colno.height);
 entries.Context=catstrings(2:end,colno.context);
 entries.Context_UseIt=catnumbers(1:end,colno.context_use);
 entries.Easel=catstrings(2:end,colno.easel);
 

 entries.TypesAvailable=unique(entries.Type);
 entries.Statustypes=unique(entries.Status);
 
 entries=orderfields(entries);
 