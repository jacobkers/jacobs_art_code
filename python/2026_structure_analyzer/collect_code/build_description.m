 function descriptionline=build_description(extrainfo,DB_props_thisim,IM_field_thisim,IM_props_thisim);    
     %first, check how much characters fit
      chars_to_place=floor(IM_field_thisim.widths_art_norm*24);
      artname=char(DB_props_thisim.FileNames);
      place_txt=char(extrainfo.place);  
      extra_removals=[{place_txt} {''}];
      artname=clean_artname_general(artname,extra_removals);
      artname_short=artname(12:end-4);
      artname_year=artname(1:4);
      size_txt=[num2str(extrainfo.truesize_cm(1)), 'x'... 
                       num2str(extrainfo.truesize_cm(2)),'cm']; 
      artname_date=Replace_underscores(artname(1:7));
      
      width_txt=num2str(DB_props_thisim.Length);
      height_txt=num2str(DB_props_thisim.Height);
      tech_txt=translate_technique(char(DB_props_thisim.Technique));
      tech_txt_shrt=clean_technique(char(DB_props_thisim.Technique));
     
     %longest name   
     name00=Replace_underscores([artname_short,blanks(1), ...
                      size_txt, blanks(1),tech_txt,blanks(1), ...
                      place_txt, blanks(1),'(',artname_year,')']);
     name0=Replace_underscores([artname_short,blanks(1), ...
                      size_txt(1:end-2), blanks(1),tech_txt_shrt,blanks(1), ...
                      place_txt, blanks(1),'(',artname_year,')']);
     name1=Replace_underscores([artname_short,blanks(1), ...
                      size_txt, blanks(1), ...
                      place_txt, blanks(1),'(',artname_year,')']);
     name2=Replace_underscores([artname_short,blanks(1), ...
                      size_txt, blanks(1), ...
                      place_txt, blanks(1),'(',artname_year,')']); 
     name4=Replace_underscores([artname_short,blanks(1)]);
     name3=Replace_underscores([place_txt, blanks(1),'(',artname_year,')']);
     name5=Replace_underscores([artname_year]);
     L00=length(name00); 
     L0=length(name0); 
     L1=length(name1);   %minus tech
     L2=length(name2);   %minus tech
     L3=length(name3);   %minus tech
     L4=length(name4);   %minus tech
     L5=length(name5);   %minus tech
     L_names=[L00 L0 L1 L2 L3 L4 L5];
     allnames=[{name00},{name0},{name1},{name2},{name3},{name4},{name5}];
     firstfit=find(1.0*(L_names<chars_to_place),1,'first');
     if~isempty(firstfit)
         descriptionline=allnames(firstfit);
     else
         descriptionline=blanks(1);
     end
     dum=1;
