function IM_props=Adapt_labeled_artimage_sizes(IM_props,DB_props,initval);
%when using numbers, image space is different
if initval.annotate
    fils=length(IM_props.widths);
    for imno=1:fils
        msg=strcat('file ', int2str(imno), ' from ',int2str(fils)); disp(msg);
        cat_index=IM_props.cat_index(imno);
        ww=IM_props.widths(imno);
        hh=IM_props.heights(imno);
        stripunits=DB_props.Lanes_to_cover(imno);
        [~,~,ww_num]=MakeNumberPicture(hh,ww,cat_index,stripunits,'vertical','calculate',initval); %dry run
        ww_tot=ww+ww_num;
        IM_props.widths(imno,1)=ww_tot;
        IM_props.heights(imno,1)=hh;
        IM_props.aspectratios(imno,1)=ww_tot/hh;  
    end
end