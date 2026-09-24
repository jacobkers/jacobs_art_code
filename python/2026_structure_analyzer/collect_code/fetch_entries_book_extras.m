function [Headers, colno,entries]=fetch_entries_book_extras(catnumbers,catstrings, initval);



%% collect info
Headers=catstrings(1,:);
 colno.sourceproject=find(strcmp(Headers,'sourceproject')); %identify type column
 colno.sourcepath=find(strcmp(Headers,'sourcepath')); %identify type column
 colno.name=find(strcmp(Headers,'name')); %identify type column
 colno.filename=find(strcmp(Headers,'filename')); %identify type column
 colno.lanes=find(strcmp(Headers,'lanes')); %identify type column

 %depending on the book, works can be linked to different contexts..
%% Specific per work: 
%specific overrides: depending on the book, works can be linked to different contexts.
%this should be specified per work
switch initval.collect.specify_context_per_work
    case 'columns_All'
        context_colname='context_code_all';
        context_use_it_colname='context_use_all';
end
colno.context=find(strcmp(Headers,context_colname)); %identify type column
colno.context_use=find(strcmp(Headers,context_use_it_colname)); %identify type column
 
 
%Define some columns for selection
 entries.SourceProjects=catstrings(2:end,colno.sourceproject);
 entries.SourcePaths=catstrings(2:end,colno.sourcepath);
 entries.Names=catstrings(2:end,colno.name);
 entries.FileNames=catstrings(2:end,colno.filename);
 entries.Lanes=catnumbers(1:end,colno.lanes-1);
 entries.Context=catstrings(2:end,colno.context);
 entries.Context_UseIt=catnumbers(1:end,colno.context_use-1);

 
 
 
 entries=orderfields(entries);
 