function [NameList,IM_props_to_place,DB_props_to_place, ArtDesign]=NameShuffle(NameList,IM_props,DB_props,ArtDesign);
%sort &select the picture list by a selection criterium 
    Nmulti=ArtDesign.Nmulti;
    Npano=ArtDesign.Npano;
    Nfillers=ArtDesign.Nfillers;   
    MSkips=ArtDesign.MSkips;        %randomly 'decimated' designs; 0=full
    PSkips=ArtDesign.PSkips;        %randomly 'decimated' designs; 0=full  
    FSkips=ArtDesign.FSkips;        %randomly 'decimated' designs; 0=full            

    %1) Get multi-lanes_to_cover; shuffle them
    multi_sel=find(IM_props.lanes_to_cover>1);   
    Nmulti=min([Nmulti length(multi_sel)]);
    multi_sel_shuffle=[];
    if 0
    while length(multi_sel_shuffle)<Nmulti;
        i0=randi(length(multi_sel));  %pick an index
        idx=multi_sel(i0); 
        alreadypicked=find(multi_sel_shuffle==idx);
        if isempty(alreadypicked)
            multi_sel_shuffle=[multi_sel_shuffle ; idx];
        end
    end
    else
        [vals,sortidx]=sort(IM_props.lanes_to_cover(multi_sel), 'descend');
        multi_sel_shuffle=multi_sel(sortidx);
    end
     
     if MSkips>1;
        multi_sel_shuffle=multi_sel_shuffle(1:MSkips:length(multi_sel_shuffle));
    end
    ArtDesign.Nmulti=length(multi_sel_shuffle);
    
    %improps.names(multi_sel)
    %improps.names(multi_sel_shuffle)
    
    %2) Get random pick from panos, but not necesarily all
    panos=find(IM_props.lanes_to_cover==1&IM_props.aspectratios>5);  %panoramic pictures
    Npano=min([Npano length(panos)]);
    
    
    switch 3
        case 1  %random picks
        pick_pano=[];
        while length(pick_pano)<Npano;
            i0=randi(length(panos));  %pick an index
            idx=panos(i0); 
            alreadypicked=find(pick_pano==idx);
            if isempty(alreadypicked)
                pick_pano=[pick_pano ; idx];
            end
        end
        case 2   %start with white
            pick_pano=panos;
            selector=IM_props.aspectratios(pick_pano);
            selector=IM_props.Hue(pick_pano);
            [~,sortix]=(sort(selector)); sortix=flipud(sortix);
            pick_pano=pick_pano(sortix);   %sorted by 'selector'; 
        case 3  %start with longest
            pick_pano=panos;
            AR=IM_props.aspectratios(pick_pano);
            [~,sortix]=sort(AR,'descend');
            pick_pano=pick_pano(sortix);   %sorted by 'selector'; 
    end
    
    if PSkips>1;
        pick_pano=pick_pano(1:PSkips:length(pick_pano));
    end
    ArtDesign.Npano=length(pick_pano);
 
    %3) Get random pick from short ones ('fillers',
    
    fillers=find(IM_props.lanes_to_cover==1);  %small pictures
    Nfillers=min([Nfillers length(fillers)]);
    pick_fillers=[];
    while length(pick_fillers)<Nfillers;
        i0=randi(length(fillers));  %pick an index
        idx=fillers(i0); 
        alreadypicked=find(pick_fillers==idx);
        if isempty(alreadypicked)
            pick_fillers=[pick_fillers ; idx];
        end
    end   
    selector=IM_props.aspectratios(pick_fillers);
    [~,sortix]=(sort(selector)); sortix=flipud(sortix);
    pick_fillers=pick_fillers(sortix);   %sorted by 'selector'; 
    
     if FSkips>1;
        pick_fillers=pick_fillers(1:FSkips:length(pick_fillers));
    end
    ArtDesign.Nfillers=length(pick_fillers);


    switch ArtDesign.place_order
        case 'MPF';  %M=multi;P=pano; F=other
        pick_idx=[multi_sel_shuffle ; pick_pano ; pick_fillers]  ;
        case 'PMF';  %M=multi;P=pano; O=other
        pick_idx=[pick_pano ; multi_sel_shuffle ; pick_fillers]  ;
    end
    

    if 0  %put all in order of brighness and ignore above
        selector=IM_props.Hue(pick_idx);
        [~,sortix]=(sort(selector)); sortix=flipud(sortix);
        pick_idx=pick_idx(sortix);   %sorted by 'selector'; 
    end 
    dum=1;
    %pick_idx points to those entries that were chosen
   
   %sorting per field property
   NameList=NameList(pick_idx);
   IM_props_to_place=structAdapt(IM_props, pick_idx); 
   DB_props_to_place=structAdapt(DB_props, pick_idx);
   


    
    
   