 function OutStructure=structAdapt(InStructure, pick_idx); 
       %updates all fields in same way without typing all the
       %fields out.
       %pick_idx is a sequence of indices obtained by sorting, selection etc.
       %Jacob Kers 2021
       
       X = fieldnames(InStructure);
      for ii=1:length(X)
         fieldcontent=InStructure.(X{ii});
         OutStructure.(X{ii})=fieldcontent(pick_idx);
      end