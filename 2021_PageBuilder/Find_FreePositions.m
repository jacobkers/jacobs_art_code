function all_ok_positions=Find_FreePositions(random_XX,random_YY,placelist,Im_field,DB_props,this_ix,canvas_h,canvas_w,canvaszones);
    %find first proper coordinate where the intended image fits 
    %by checking all occupied areas;
    [picno,~]=size(placelist); 
    all_ok_positions=1*random_XX; okedges=0*random_XX;
        
    %size of each image is determined by # of lanes OR size
    Lanes_to_cover=DB_props.Lanes_to_cover;
 
    %length of image you would expect:
    striplengths=Lanes_to_cover.*Im_field.aspectratios;
    %corretion if too long (also corrected later)
    this_striplength=min([floor(canvas_w) striplengths(this_ix)]);
    this_Lanes_to_cover=Lanes_to_cover(this_ix);
    xhdist=(this_striplength)/2; 
    yhdist=(this_Lanes_to_cover)/2;
    
    %% 1) forbid all positions of the random walk that are in occupied image space
    %this happens when images are within the combined half-sizes
    if ~isempty(placelist)        
        for ii=1:picno
            okfreespace=0*random_XX; 
            xp=placelist(ii,2);
            yp=placelist(ii,1);
            placed_idx=placelist(ii,3);
            xdist=(striplengths(placed_idx))/2+xhdist; %side borders of image       
            ydist=(Lanes_to_cover(placed_idx))/2+yhdist; %topbot borders
            sel1=find(((random_XX<=xp-xdist|random_XX>=xp+xdist)|(random_YY<=yp-ydist|random_YY>=yp+ydist)));
            okfreespace(sel1)=1; 
            all_ok_positions=all_ok_positions&okfreespace;
        end
      
    end
    %% 2) Forbid allpositions too close to edges for this image
     sel2=find(  (random_XX<(canvas_w-xhdist))&...
                (random_XX>xhdist)&...
                (random_YY<(canvas_h-yhdist))&...
                (random_YY>=(yhdist+1)));
    okedges(sel2)=1;
    all_ok_positions=all_ok_positions&okedges;  %these are all positions based on space
    
      %% 3 forbid by checking a pre-made image for forbidden zones
        %these can later be 'soft borders', not counting for a long image
     
    