function allok=Find_FreePositions(XX,YY,placelist,imstoplace,this_ix,hh,ww);
    %find first proper coordinate by checking all occupied areas;
     
    allok=1*XX; okedges=0*XX;
    striplengths=imstoplace.lanes.*imstoplace.aspectratios;   
    xhdist=(striplengths(this_ix))/2;
    yhdist=(imstoplace.lanes(this_ix))/2;
    if ~isempty(placelist)
        [picno,~]=size(placelist); 
        for ii=1:picno
            okfreespace=0*XX; 
            xp=placelist(ii,2);
            yp=placelist(ii,1);
            placed_idx=placelist(ii,3);
            xdist=(striplengths(placed_idx))/2+(striplengths(this_ix))/2;        
            ydist=(imstoplace.lanes(placed_idx))/2+(imstoplace.lanes(this_ix))/2;
            sel1=find(((XX<=xp-xdist|XX>=xp+xdist)|(YY<=yp-ydist|YY>=yp+ydist)));
            okfreespace(sel1)=1; 
            allok=allok&okfreespace;
        end
    end
    %Then, check for edges
    sel2=find(  (XX<(ww-xhdist-1))&...
                (XX>xhdist+2)&...
                (YY<(hh-yhdist-1))&...
                (YY>=(yhdist+2)));
    okedges(sel2)=1;
    allok=allok&okedges;  %these are all positions based on space
    
    