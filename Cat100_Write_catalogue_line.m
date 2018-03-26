 function Cat_100_Write_catalogue_line(FileName,catnums,ImIdx);
        %build catalogue text line
        placeno=num2str((catnums(ImIdx,1)));
        width=num2str((catnums(ImIdx,4)));
        height=num2str(catnums(ImIdx,5));
        tech=char(cattext(ImIdx+1,3));
        price=num2str((catnums(ImIdx,6))); 
        disp([placeno, blanks(1) ,'"',FileName(12:end-4),'"',blanks(1), ...
             tech, ';',blanks(1), width, 'x',height,'cm', blanks(1),...
             '(',FileName(1:4),')',blanks(1), 'Eur' ,blanks(1), price,',-' ]) ;  