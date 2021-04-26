function [placed, not_placed, placelist,hh,ww]=workset_Placethem(workset,ArtDesign,initval)
%try to place images by random walking
%JacobKers2021

IM_props=workset.to_place.IM_props;
DB_props=workset.to_place.DB_props;                  
[hh,ww]=SetImageSize(IM_props,DB_props,ArtDesign,initval);                
N_to_tryplacing=length(DB_props.lanes_to_cover);
placelist=[];   %first one in center
placed=[];
not_placed=[];
for jj=1:N_to_tryplacing; 
        placing_succes=0;
        %we try at max three routes
        for try_i=1:3
            if ~placing_succes
                [XX,YY]=BuildRandomWalk(IM_props,DB_props,hh,ww,jj,ArtDesign.startpos);
                allok=Find_FreePositions(XX,YY,placelist,IM_props,DB_props,jj,hh,ww);
                firstok=min(find(allok==1)); %place that fits
                if ~isempty(firstok);
                    placing_succes=1;
                    CX=XX(1:firstok);
                    CY=YY(1:firstok);
                end
            end
        end
        if placing_succes
                placed=[placed ; jj];
                placelist=[placelist; [CY(firstok) CX(firstok) jj]];
        else
            not_placed=[not_placed ; jj];  
        end
        
end

function [hh,ww]=SetImageSize(IM_props,DB_props,ArtDesign, initval)
     %SetImageSize, in two ways: 
     %1) 'artwork': make one page that will
     %approximately fit most works selected to place (classic option)
     %2  'catalogue': fixed size, multiple pages will be made
   
     im_AR=ArtDesign.AspectRatioImage;
     lanes_to_cover=DB_props.lanes_to_cover;  %serves as stripheight
     switch initval.style
        case 'artwork' 
            
            ImageFillFraction=ArtDesign.ImageFillFraction; 
            fillfract=ImageFillFraction;

            aspectratios=IM_props.aspectratios; 
         
            normlength=sum(aspectratios.*(lanes_to_cover^2));  %surface of pictures in stripheight units
            AA=normlength/fillfract;  %surface to offer (sets margins)

            %final page size
            hh=round(AA/im_AR)^0.5;
            ww=im_AR*hh;    
        case 'catalogue' 
            hh=ArtDesign.lanes_per_page;
            ww=im_AR*hh;
    end