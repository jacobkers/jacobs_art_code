 function catline=Cat_100_Write_catalogue_line(Headers,catnumbers,catstrings,ImIdx);
     %build catalogue text line
    %Define some columns for selection
     col_index=find(strcmp(Headers,'index')); %identify type column 
     col_place=find(strcmp(Headers,'place')); %identify type column
     col_width=find(strcmp(Headers,'length')); %identify type column
     col_height=find(strcmp(Headers,'height')); %identify type column
     col_technique=find(strcmp(Headers,'technique')); %identify type column
     col_filename=find(strcmp(Headers,'filename')); %identify type column
     col_sold=find(strcmp(Headers,'sold')); %identify type column
 
%Define some columns for selection
    FileIndex=catnumbers(1:end,col_index);
    FileNames=catstrings(1:end,col_filename);
    Technique=catstrings(1:end,col_technique);
    Widths=catnumbers(1:end,col_width);
    Heights=catnumbers(1:end,col_height);
    Sold=catstrings(1:end,col_sold);
    Place=catstrings(1:end,col_place);
        
        
    width=num2str(Widths(ImIdx));
    height=num2str(Heights(ImIdx));
    tech=char(Technique(ImIdx));
    FileName=char(FileNames(ImIdx));
    catline=([num2str(ImIdx), blanks(1) ,'"',FileName(12:end-4),'"',blanks(1), ...
             tech, ';',blanks(1), width, 'x',height,'cm', blanks(1),...
             '(',FileName(1:4),')',blanks(1) ]);
         