 function catline=Cat100_Write_catalogue_line(Headers,catnumbers,catstrings,ImIdx);
     %build catalogue text line
    %Define some columns for selection
  includeprice=0;
 col_index=find(strcmp(Headers,'index')); %identify type column
 col_type=find(strcmp(Headers,'main/other')); %identify type column 
 col_place=find(strcmp(Headers,'place')); %identify type column
 col_technique=find(strcmp(Headers,'technique')); %identify type column
 col_filename=find(strcmp(Headers,'filename')); %identify type column
 col_ranked=find(strcmp(Headers,'ranking')); %identify type column
 col_sold=find(strcmp(Headers,'sold')); %identify type column
 col_owner=find(strcmp(Headers,'owner')); %identify type column
 col_show=find(strcmp(Headers,'show')); %identify type column
 col_where=find(strcmp(Headers,'where')); %identify type column
 col_lanes=find(strcmp(Headers,'lanes')); %identify type column
 col_price=find(strcmp(Headers,'price')); %identify type column
 col_h=find(strcmp(Headers,'height')); %identify type column
 col_L=find(strcmp(Headers,'length')); %identify type column
 
%Define some columns for selection
 FileIndex=catnumbers(1:end,col_index);
 Type=catstrings(1:end,col_type);
 Place=catstrings(1:end,col_place);
 Technique=catstrings(1:end,col_technique);
 FileNames=catstrings(1:end,col_filename);
 Ranking=catnumbers(1:end,col_ranked);
 Sold=catstrings(1:end,col_sold);
 Owner=catstrings(1:end,col_owner);
 Owner=catstrings(2:end,col_owner);
 Where=catstrings(2:end,col_where);
 Lanes=catnumbers(1:end,col_lanes);
 Price=catnumbers(1:end,col_price);
 Widths=catnumbers(1:end,col_h);
 Heights=catnumbers(1:end,col_L);
        
    width=num2str(Widths(ImIdx));
    height=num2str(Heights(ImIdx));
    tech=char(Technique(ImIdx));
    price=num2str(Price(ImIdx));
    FileName=char(FileNames(ImIdx));
    if includeprice&(price~=0)
    catline=([num2str(ImIdx), blanks(1) ,'"',FileName(12:end-4),'"',blanks(1), ...
             tech, ';',blanks(1), width, 'x',height,'cm', blanks(1),...
             '(',FileName(1:4),')',blanks(1) ,'Eur',price,',-']);
    else
        catline=([num2str(ImIdx), blanks(1) ,'"',FileName(12:end-4),'"',blanks(1), ...
             tech, ';',blanks(1), width, 'x',height,'cm', blanks(1),...
             '(',FileName(1:4),')',blanks(1)]);
    end
         