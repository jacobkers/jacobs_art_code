function [placed, not_placed, placelist,hh_canvas_lns,ww_canvas_lns]=workset_Placethem(workset,artdesign,initval)
%try to place images by random walking
%JacobKers2021

IM_field=workset.to_place.IM_field;
%IM_props=workset.to_place.IM_props;
DB_props=workset.to_place.DB_props;                  

[hh_canvas_lns,ww_canvas_lns,canvas_zones,canvas_hard,canvas_soft]=SetCanvas(IM_field,DB_props,artdesign,initval);                
N_to_tryplacing=length(DB_props.Lanes_to_cover);
placelist=[];   %first one in center
placed=[];
not_placed=[];
for jj=1:N_to_tryplacing;
        placing_succes=0;
        %we try at max three routes
        for try_i=1:1
            if ~placing_succes
                [RX,RY]=BuildRandomWalk(IM_field,DB_props,hh_canvas_lns,ww_canvas_lns,jj,artdesign.startpos);
                allok=Find_FreePositions(RX,RY,placelist,IM_field,DB_props,jj,hh_canvas_lns,ww_canvas_lns,canvas_hard,canvas_soft,artdesign.pixperlane);
                firstok=min(find(allok==1)); %place that fits
                if ~isempty(firstok);
                    placing_succes=1;                   
                    place_y=RY(firstok);
                    place_x=RX(firstok);
                    LX=set_shiftline(place_x,ww_canvas_lns,initval);   
                    LY=place_y*ones(length(LX),1);
                    sideok=Find_FreePositions(LX,LY,placelist,IM_field,DB_props,jj,hh_canvas_lns,ww_canvas_lns,canvas_hard,canvas_soft,artdesign.pixperlane);
                    sidemost_ok=max(find(sideok==1)); %sidemost place that fits
                    place_x=LX(sidemost_ok);
             
                end
            end
        end
        if placing_succes
                placed=[placed ; jj];
                [place_y place_x jj]
                placelist=[placelist; [place_y place_x jj]];
        else
            not_placed=[not_placed ; jj];  
        end
        
end

function LX=set_shiftline(place_x,ww_canvas_lns,initval)
%leftshift or rightshift, 100 per unit width
layout_option=initval.artdesign.justification; 
switch layout_option
    case 'all_centershift'
       shift_to_x=ww_canvas_lns/2;;   
    case 'all_leftshift'
       shift_to_x=0;  
    case 'sections'
        if place_x < ww_canvas_lns/4 
            shift_to_x=0; 
        end  
        if (place_x >= ww_canvas_lns/4)&&(place_x < ww_canvas_lns/2)
            shift_to_x=ww_canvas_lns/2; 
        end
        if (place_x >= ww_canvas_lns/2)&&(place_x < 3*ww_canvas_lns/4)
            shift_to_x=ww_canvas_lns/2; 
        end
        if place_x >= 3*ww_canvas_lns/4 
            shift_to_x=ww_canvas_lns; 
        end 
end
LX=(linspace(place_x, shift_to_x,100*abs(place_x-shift_to_x)))';