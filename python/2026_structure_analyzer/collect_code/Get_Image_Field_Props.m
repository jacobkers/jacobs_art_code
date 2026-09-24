function IM_field=Get_Image_Field_Props(IM_props,DB_props,initval,OtherLists);
%%Define the space that will contain image, annottion, framing etc
if (initval.artdesign.annotate)
    fils=length(IM_props.widths);
    %add section name and color
    if exist('OtherLists')   
        IM_field.context_colors_R=OtherLists.colors_R(1:fils);  %  
        IM_field.context_colors_G=OtherLists.colors_G(1:fils);  %index of related story   
        IM_field.context_colors_B=OtherLists.colors_B(1:fils);  %index of related story  
        IM_field.context_section=OtherLists.paragraph_titles(1:fils); %name of story
    end  
    for imno=1:fils
        msg=strcat('file ', int2str(imno), ' from ',int2str(fils)); disp(msg);
        cat_index=IM_props.cat_index(imno);
        ww_art=IM_props.widths(imno);
        hh_art=IM_props.heights(imno);        
        stripunits=DB_props.Lanes_to_cover(imno);        
        %calculate size of annotation image
        [~, hh_annot,ww_annot,~]=MakeAnnotationPicture(hh_art, ww_art,' ',stripunits,'vertical','calculate',initval,[]);        
        hh_framestrip=ceil(initval.artdesign.heights_framestrip*hh_art/stripunits);        
        %art area size
        IM_field.widths_art(imno,1)=ww_art;
        IM_field.heights_art(imno,1)=hh_art;
        
        %annotation field size
        IM_field.widths_annot(imno,1)=ww_annot;
        IM_field.heights_annot(imno,1)=hh_annot;        
        IM_field.heights_framestrip(imno,1)=hh_framestrip; %frame strip size
        
        %to be used for placement: full field size
        ww_tot=ww_art+ww_annot;  %total field width
        hh_tot=hh_art+2*hh_framestrip;           %total field height
        
        IM_field.aspectratios(imno,1)=ww_tot/hh_tot;         
        IM_field.heights(imno,1)=hh_tot;
        IM_field.widths(imno,1)=ww_tot;
        IM_field=orderfields(IM_field);
        
        %all same, normalized on strip unit height
        hh_unit=round(hh_tot/stripunits);
        IM_field.heights_annot_norm(imno,1)=IM_field.heights_annot(imno,1)/hh_unit;
        IM_field.widths_annot_norm(imno,1)=IM_field.widths_annot(imno,1)/hh_unit;
        IM_field.heights_art_norm(imno,1)=IM_field.heights_art(imno,1)/hh_unit;
        IM_field.heights_framestrip_norm(imno,1)=IM_field.heights_framestrip(imno,1)/hh_unit;
        IM_field.widths_norm(imno,1)=IM_field.widths(imno,1)/hh_unit;
        IM_field.widths_art_norm(imno,1)=IM_field.widths_art(imno,1)/hh_unit;
       dum=1;
    end
end