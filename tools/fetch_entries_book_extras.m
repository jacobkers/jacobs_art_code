function [Headers, colno,entries]=fetch_entries_book_extras(catnumbers,catstrings, CatName);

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
 colno.sourceproject=find(strcmp(Headers,'sourceproject')); %identify type column
 colno.sourcepath=find(strcmp(Headers,'sourcepath')); %identify type column
 colno.name=find(strcmp(Headers,'name')); %identify type column
 colno.filename=find(strcmp(Headers,'filename')); %identify type column
 colno.lanes=find(strcmp(Headers,'lanes')); %identify type column
 colno.context=find(strcmp(Headers,context)); %identify type column
 colno.context_use=find(strcmp(Headers,context_use)); %identify type column
 
%Define some columns for selection
 entries.SourceProjects=catstrings(2:end,colno.sourceproject);
 entries.SourcePaths=catstrings(2:end,colno.sourcepath);
 entries.Names=catstrings(2:end,colno.name);
 entries.FileNames=catstrings(2:end,colno.filename);
 entries.Lanes=catnumbers(1:end,colno.lanes-1);
 entries.Context=catstrings(2:end,colno.context);
 entries.Context_UseIt=catnumbers(1:end,colno.context_use-1);

 entries=orderfields(entries);
 