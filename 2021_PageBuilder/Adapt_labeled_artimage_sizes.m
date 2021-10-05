function IM_props=Adapt_labeled_artimage_sizes(IM_props,DB_props,initval);
%when using numbers, image space is different: add and extended field
%if this was not done before
if (initval.annotate) &&(~isfield(IM_props, 'widths_ori'))
    fils=length(IM_props.widths);
    for imno=1:fils
        msg=strcat('file ', int2str(imno), ' from ',int2str(fils)); disp(msg);
        cat_index=IM_props.cat_index(imno);
        ww=IM_props.widths(imno);
        hh=IM_props.heights(imno);
        stripunits=DB_props.Lanes_to_cover(imno);
        %[~,~,ww_num]=MakeNumberPicture(hh,ww,cat_index,stripunits,'vertical','calculate',initval); %dry run
        %underconstruction
        [~, hh_num,ww_num,~]=MakeAnnotationPicture(hh, ww,' ',stripunits,'vertical','calculate',initval,[]);
        ww_tot=ww+ww_num;
        IM_props.widths_ori(imno,1)=ww;
        IM_props.aspectratios_ori(imno,1)=ww/hh;  
        
        IM_props.widths(imno,1)=ww_tot;
        IM_props.aspectratios(imno,1)=ww_tot/hh;  
    end
end