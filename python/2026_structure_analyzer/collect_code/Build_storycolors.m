 function Stories_text_and_color=Build_storycolors(IM_field,DB_props,IM_props,placed,targetheight,initval)
 %collect section titles and colors used for this page
 Contexts_thispage=DB_props.Context(placed);
 RGBlist_thispage=[  IM_field.context_colors_R(placed)... 
            IM_field.context_colors_G(placed)...
            IM_field.context_colors_B(placed)];
 Titles_thispage=IM_field.context_section(placed); 
 Chapters_thispage=IM_props.chapter_numbers(placed);
 Sections_thispage=IM_props.paragraph_numbers(placed);
 %clean up 1 
 [vals, idx]=unique(Contexts_thispage);
 RGBs=RGBlist_thispage(idx,:);
 Titles=Titles_thispage(idx,:);
 Chapters=Chapters_thispage(idx,:);
 Sections=Sections_thispage(idx,:);
 
 
 %clean up 2
 [vals, idx3]=unique(Titles);
 RGBs_u=RGBs(idx3,:);
 Titles_u=Titles(idx3,:);
 Chapters_u=Chapters(idx3,:);
 Sections_u=Sections(idx3,:);
 
 %sort
 Numbers=Chapters_u+Sections_u/10;
 [val, idx2]=sort(Numbers);
 RGBs_us=RGBs_u(idx2,:);
 Titles_us=Titles_u(idx2,:);
 Chapters_us=Chapters_u(idx2,:);
 Sections_us=Sections_u(idx2,:);
 
Stories_text_and_color=[]; 
for li=1:length(Titles_us)
    extrainfo.RGB=RGBs_us(li,:);
    annot=['Hfst.', num2str(Chapters_us(li)),'.', num2str(Sections_us(li)), ' ' ,char(Titles_us{li})];
    orientation='horizontal';
    labelim=MakeLabelPicture(targetheight,annot,orientation,initval,extrainfo);
    Stories_text_and_color=[Stories_text_and_color labelim];
end
%add 'verhaal'
extrainfo.RGB=[255 255 0];
annot=['Verhaal '];
orientation='horizontal';
labelim=MakeLabelPicture(targetheight,annot,orientation,initval,extrainfo);
Stories_text_and_color=[Stories_text_and_color labelim];
if 1 %black lines top bottom  
    edge_width1=1;
    edge_width2=1;
    RGB=[0 0 0];
    for ii=1:3
        Stories_text_and_color(1:edge_width1,:,ii)=RGB(ii); %top
        Stories_text_and_color(end-edge_width2+1:end,:,ii)=RGB(ii); %bot
%       Stories_text_and_color(:,end-edge_width2+1:end,ii)=RGB(ii); %right
%       Stories_text_and_color(:,1:edge_width1,ii)=RGB(ii); %left
    end
end