 function catline=Write_catalogue_line(entries,ImIdx);
     %build catalogue text line     
    width=num2str(entries.Length(ImIdx));
    height=num2str(entries.Height(ImIdx));
    tech=char(entries.Technique(ImIdx));
    price=num2str(entries.Price(ImIdx));
    FileName=char(entries.FileNames(ImIdx));
     catline=([num2str(ImIdx), blanks(1) ,'"',FileName(12:end-4),'"',blanks(1), ...
             tech, ';',blanks(1), width, 'x',height,'cm', blanks(1),...
             '(',FileName(1:4),')',blanks(1)]);
         