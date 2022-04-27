function [placed, not_placed, placelist,hh_canvas_lns,ww_canvas_lns]=workset_Placethem(workset,artdesign,initval)
%try to place images by random walking
%JacobKers2021

IM_field=workset.to_place.IM_field;
%IM_props=workset.to_place.IM_props;
DB_props=workset.to_place.DB_props;                  

[hh_canvas_lns,ww_canvas_lns,canvas_zones]=SetCanvas(IM_field,DB_props,artdesign,initval);                
N_to_tryplacing=length(DB_props.Lanes_to_cover);
placelist=[];   %first one in center
placed=[];
not_placed=[];
for jj=1:N_to_tryplacing; 
        placing_succes=0;
        %we try at max three routes
        for try_i=1:2
            if ~placing_succes
                [RX,RY]=BuildRandomWalk(IM_field,DB_props,hh_canvas_lns,ww_canvas_lns,jj,artdesign.startpos);
                allok=Find_FreePositions(RX,RY,placelist,IM_field,DB_props,jj,hh_canvas_lns,ww_canvas_lns,canvas_zones);
                firstok=min(find(allok==1)); %place that fits
                if ~isempty(firstok);
                    placing_succes=1;                   
                    place_y=RY(firstok);
                    place_x=RX(firstok);
                    %try leftshift
                    LX=(linspace(place_x,0,100*place_x))';   %100 pe unit width
                    LY=place_y*ones(length(LX),1);
                    leftok=Find_FreePositions(LX,LY,placelist,IM_field,DB_props,jj,hh_canvas_lns,ww_canvas_lns);
                    leftmost_ok=max(find(leftok==1)); %leftmost place that fits
                    place_x=LX(leftmost_ok);
                end
            end
        end
        if placing_succes
                placed=[placed ; jj];
                placelist=[placelist; [place_y place_x jj]];
        else
            not_placed=[not_placed ; jj];  
        end
        
end

function [hh,ww,canvas_zones]=SetCanvas(IM_field,DB_props,artdesign, initval)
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
           canvas=imread(canvas_source);
     else
           canvas=[];
     end
     if ~isempty(canvas) 
         canvas_zones=find_canvas_zones(hh,ww, canvas);
     else
         canvas_zones=[];
     end
     
     function canvas_zones=find_canvas_zones(hh,ww,canvas)
         %this function finds occupied coordinates in a 'canvas'
         %image and translates them in forbidden or allowed coordinates
         canvas_zones=[];
         
         
         