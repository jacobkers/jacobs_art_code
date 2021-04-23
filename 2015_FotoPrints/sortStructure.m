 function OutStructure=sortStructure(InStructure, pick_idx); 
       %reshuffle and sort all fields in same way without typing all the
       %fields out.
       X = fieldnames(InStructure);
      for ii=1:length(X)
         fieldcontent=InStructure.(X{ii});
         OutStructure.(X{ii})=fieldcontent(pick_idx);
      end