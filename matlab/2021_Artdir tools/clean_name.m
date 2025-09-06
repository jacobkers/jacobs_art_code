    function  FileNameOut=clean_name(FileNameIn);
       %clean filename if starting with number
    
       FileNameOut=FileNameIn;
      %% remove anything beyond '_copy' (includes extension)
        k = strfind(FileNameOut, '_copy');
        if ~isempty(k)
            FileNameOut=strcat(FileNameOut(1:k-1),'.jpg');
        end
        
        %% replace double __ by single
        k = strfind(FileNameOut, '__');
        if ~isempty(k)
            FileNameOut=strcat(FileNameOut(1:k),strcat(FileNameOut(k+2:end)));
            %disp(FileNameOut);
        end
        
        %% replace double space by single
        k = strfind(FileNameOut, '  ');
        if ~isempty(k)
            FileNameOut=[FileNameOut(1:k),strcat(FileNameOut(k+2:end))];
            %disp(FileNameOut);
        end
        
        %% add year code if not full '1900_00_00';
        namestart=find(isletter(FileNameOut), 1 );
        if namestart==9  %days missing
            FileNameOut=strcat(FileNameOut(1:namestart-2),'_00 ',FileNameOut(namestart-1:end));
            
        end        
        if (namestart==5)%days missing, no space
            FileNameOut=[FileNameOut(1:namestart-1),'_00_00',FileNameOut(namestart-1:end)];
            %disp(FileNameOut);
        end
        if (namestart==6)%days missing, space
            FileNameOut=[FileNameOut(1:namestart-2),'_00_00',FileNameOut(namestart-1:end)];
            %disp(FileNameOut);
        end
        
        namestart=find(isletter(FileNameOut), 1 );
        if strcmp(FileNameOut(namestart-1),'_')  %remove underscore start
            FileNameOut=[FileNameOut(1:namestart-2),blanks(1),FileNameOut(namestart:end)];
        end   
        
         