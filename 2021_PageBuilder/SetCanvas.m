function [hh,ww,canvas_zones,canvas_hard,canvas_soft]=SetCanvas(IM_field,DB_props,artdesign, initval)
     %SetImageSize, in two ways: 
     %1) 'artwork': make one page that will
     %approximately fit most works selected to place (classic option)
     %2  'catalogue': fixed size, multiple pages will be made
   
     im_AR=artdesign.AspectRatioImage;
     Lanes_to_cover=DB_props.Lanes_to_cover;  %serves as stripheight
     switch initval.style
        case 'artwork' 
            ImageFillFraction=artdesign.ImageFillFraction; 
            fillfract=ImageFillFraction;
            aspectratios=IM_field.aspectratios;          
            normlength=sum(aspectratios.*(Lanes_to_cover^2));  %surface of pictures in stripheight units
            AA=normlength/fillfract;  %surface to offer (sets margins)

            %final page size
            hh=round(AA/im_AR)^0.5;
            ww=im_AR*hh;    
        case 'catalogue' 
            hh=artdesign.lanes_per_page;
            ww=im_AR*hh;
                       
        case 'card' 
            hh=artdesign.lanes_per_page;
            ww=im_AR*hh;
     end
     %finally, load canvas and analyze where the occupied zones are:
     
     canvas_source=[initval.outpath_main, artdesign.canvas];
     if exist(canvas_source, 'file')==2
           canvas_ori=imread(canvas_source);
           h1=round(artdesign.lanes_per_page*artdesign.pixperlane);
           w1=round(h1*artdesign.AspectRatioImage);
           canvas=Deform_it(canvas_ori,w1,h1);
     else
           canvas=[];
     end
     if ~isempty(canvas) 
         [canvas_zones,canvas_hard,canvas_soft]=find_canvas_zones(hh,ww, canvas);
     else
         canvas_zones=[];
         canvas_hard=[];
         canvas_soft=[];
     end
     
     function [canvas_zones,canvas_hard,canvas_soft]=find_canvas_zones(hh,ww,canvas)
         %this function finds occupied coordinates in a 'canvas'
         %image and translates them in forbidden or allowed coordinates
         canvas_gray=-sum(canvas,3);
         canvas_norm=canvas_gray-min(canvas_gray);
         canvas_norm=canvas_norm/max(canvas_norm(:));
         [rr,cc]=size(canvas_norm);
         [XX,YY]=meshgrid(1:rr,1:cc);
         sel_hard=find(canvas_norm>0.5);
         sel_soft=find(canvas_norm>0&canvas_norm<0.5);
         canvas_zones.hard_x=XX(sel_hard);
         canvas_zones.hard_y=YY(sel_hard);
         canvas_zones.soft_x=XX(sel_soft);
         canvas_zones.soft_y=YY(sel_soft);
         dum=1;
         canvas_hard=0*canvas_norm;
         canvas_soft=0*canvas_norm;
         canvas_hard(sel_hard)=1;
         canvas_soft(sel_soft)=1;