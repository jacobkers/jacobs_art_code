 function Stories_text_and_color=Build_storycolors(IM_field,DB_props, placed)
 RGBlist=[  IM_field.context_colors_R(placed)... 
            IM_field.context_colors_G(placed)...
            IM_field.context_colors_B(placed)];
 [vals, idx]=unique(DB_props.Context(placed));    
 RGBs=RGBlist(idx,:);
 
 Stories_text_and_color=1