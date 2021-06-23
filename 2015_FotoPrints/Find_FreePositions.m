function allok=Find_FreePositions(XX,YY,placelist,Im_props,DB_props,this_ix,canvas_h,canvas_w);
    %find first proper coordinate by checking all occupied areas;
    [picno,~]=size(placelist); 
    allok=1*XX; okedges=0*XX;
        
    %size of eachimage is determined by # of lanes OR size
    Lanes_to_cover=DB_props.Lanes_to_cover;
    
    %an image cannot be extending beyond the canwvas width.
    %That implies a max striplength (with some margin). This is also
    %accounted for later when building the image       
    striplengths=Lanes_to_cover.*Im_props.aspectratios; 
    this_striplength=min([floor(canvas_w) striplengths(this_ix)]);
    this_Lanes_to_cover=Lanes_to_cover(this_ix);
    xhdist=(this_striplength)/2; 
    yhdist=(this_Lanes_to_cover)/2;
    if ~isempty(placelist)
        %unflag all positions of the random walk that run through occupied
        %space
        for ii=1:picno
            okfreespace=0*XX; 
            xp=placelist(ii,2);
            yp=placelist(ii,1);
            placed_idx=placelist(ii,3);
            xdist=(striplengths(placed_idx))/2+xhdist;        
            %ydist=(Lanes_to_cover(placed_idx))/2+yhdist/2;
            ydist=(Lanes_to_cover(placed_idx))/2+yhdist;
            sel1=find(((XX<=xp-xdist|XX>=xp+xdist)|(YY<=yp-ydist|YY>=yp+ydist)));
            okfreespace(sel1)=1; 
            allok=allok&okfreespace;
        end
    end
    %Then, check for edges
%     sel2=find(  (XX<(ww-xhdist-1))&...
%                 (XX>xhdist+2)&...
%                 (YY<(hh-yhdist-1))&...
%                 (YY>=(yhdist+2)));
     sel2=find(  (XX<(canvas_w-xhdist))&...
                (XX>xhdist)&...
                (YY<(canvas_h-yhdist))&...
                (YY>=(yhdist+1)));
    okedges(sel2)=1;
    allok=allok&okedges;  %these are all positions based on space
    
    