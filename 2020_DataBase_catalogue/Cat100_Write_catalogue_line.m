 function catline=Cat100_Write_catalogue_line(Headers,entries,list_no,ii,initval);
     %build catalogue text line
     
    width=num2str(entries.Length(ii));
    height=num2str(entries.Height(ii));
    tech=char(entries.Technique(ii));
    price=num2str(entries.Price(ii));
    FileName=char(entries.FileNames(ii));
    if initval.addprice&(price~=0)
    catline=([num2str(list_no), blanks(1) ,'"',FileName(12:end-4),'"',blanks(1), ...
             tech, ';',blanks(1), width, 'x',height,'cm', blanks(1),...
             '(',FileName(1:4),')',blanks(1) ,'Eur',price,',-']);
    else
        catline=([num2str(list_no), blanks(1) ,'"',FileName(12:end-4),'"',blanks(1), ...
             tech, ';',blanks(1), width, 'x',height,'cm', blanks(1),...
             '(',FileName(1:4),')',blanks(1)]);
    end
         