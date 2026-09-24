function all_ok_positions=Find_FreePositions(random_XX,random_YY,placelist,Im_field,DB_props,this_ix,canvas_h,canvas_w,canvas_hard,canvas_soft,pixperlane)
    %find first proper coordinate where the intended image fits 
    %by checking all occupied areas;
    [picno,~]=size(placelist); 
    all_ok_positions=1*random_XX; 
           
    %size of each image is determined by # of lanes OR size
    Lanes_to_cover=DB_props.Lanes_to_cover;
 
    %length of image you would expect:
    striplengths=Lanes_to_cover.*Im_field.aspectratios;
    %corretion if too long (also corrected later)
    thisname=DB_props.FileNames(this_ix);
    this_striplength=min([floor(canvas_w) striplengths(this_ix)]);
    this_lanes_to_cover=Lanes_to_cover(this_ix);
    xhdist=(this_striplength)/2; 
    yhdist=(this_lanes_to_cover)/2;
    
    %% 1) forbid all positions of the random walk that are in occupied image space
    %this happens when images are within the combined half-sizes
    if ~isempty(placelist)        
        for ii=1:picno
            okfreespace_checkperim=0*random_XX; 
            xp=placelist(ii,2);
            yp=placelist(ii,1);
            placed_idx=placelist(ii,3);
            xdist=(striplengths(placed_idx))/2+xhdist; %side borders of image       
            ydist=(Lanes_to_cover(placed_idx))/2+yhdist; %topbot borders
            sel1=find(((random_XX<=xp-xdist|random_XX>=xp+xdist)|(random_YY<=yp-ydist|random_YY>=yp+ydist)));
            okfreespace_checkperim(sel1)=1; 
            all_ok_positions=all_ok_positions&okfreespace_checkperim;
        end
      
    end
    %% 2) Forbid allpositions too close to edges for this image
    ok_edges=0*random_XX;
    sel2=find(  (random_XX<(canvas_w-xhdist))&...
                (random_XX>xhdist)&...
                (random_YY<(canvas_h-yhdist))&...
                (random_YY>=(yhdist+1)));
    ok_edges(sel2)=1;
    all_ok_positions=all_ok_positions&ok_edges;
    
    %% 3 forbid by checking a pre-made image for forbidden zones
    blockzone_im=canvas_hard | canvas_soft ;
    if ~isempty(blockzone_im)
    %not counting for a long image 
    if this_striplength <(canvas_w/2.5)
        random_XX_realpix=random_XX*pixperlane;
        random_YY_realpix=random_YY*pixperlane;
        
        thisim=ones(round(pixperlane*this_lanes_to_cover), round(pixperlane*this_striplength)); 
        forbidden_im=get_forbidden_areas(blockzone_im,thisim);
        ok_canvas=get_okayXY_from_areas(random_XX_realpix,random_YY_realpix,forbidden_im);    
        all_ok_positions=all_ok_positions & ok_canvas;  %these are all positions based on space
    end
    end
    dum=1;
