function out_set=NameShuffle(in_set,ArtDesign);
%sort &select the picture list by a selection criterium 

    Nmulti=ArtDesign.Nmulti;
    Npano=ArtDesign.Npano;
    Nfillers=ArtDesign.Nfillers;   
    MSkips=ArtDesign.MSkips;        %randomly 'decimated' designs; 0=full
    PSkips=ArtDesign.PSkips;        %randomly 'decimated' designs; 0=full  
    FSkips=ArtDesign.FSkips;        %randomly 'decimated' designs; 0=full            

    %% 1) Get multi-Lanes_to_cover; shuffle them
    multi_sel=find(in_set.DB_props.Lanes_to_cover>1);   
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
        [vals,sortidx]=sort(in_set.DB_props.Lanes_to_cover(multi_sel), 'descend');
        multi_sel_shuffle=multi_sel(sortidx);
    end     
     if MSkips>1;
        multi_sel_shuffle=multi_sel_shuffle(1:MSkips:length(multi_sel_shuffle));
    end

    %% 2) Get random pick from panos, but not necesarily all
    panos=find(in_set.DB_props.Lanes_to_cover==1&in_set.IM_props.aspectratios>5);  %panoramic pictures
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
            selector=in_set.IM_props.aspectratios(pick_pano);
            selector=in_set.IM_props.Hue(pick_pano);
            [~,sortix]=(sort(selector)); sortix=flipud(sortix);
            pick_pano=pick_pano(sortix);   %sorted by 'selector'; 
        case 3  %start with longest
            pick_pano=panos;
            AR=in_set.IM_props.aspectratios(pick_pano);
            [~,sortix]=sort(AR,'descend');
            pick_pano=pick_pano(sortix);   %sorted by 'selector'; 
    end    
    if PSkips>1;
        pick_pano=pick_pano(1:PSkips:length(pick_pano));
    end
    
    
    %% 3) Get random pick from short ones ('fillers',    
    fillers=find((in_set.DB_props.Lanes_to_cover==1)&...
                 (in_set.IM_props.aspectratios<=5));  %small pictures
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
    selector=in_set.IM_props.aspectratios(pick_fillers);
    [~,sortix]=(sort(selector)); sortix=flipud(sortix);
    pick_fillers=pick_fillers(sortix);   %sorted by 'selector'; 
    
     if FSkips>1;
        pick_fillers=pick_fillers(1:FSkips:length(pick_fillers));
    end

    switch ArtDesign.place_order
        case 'MPF';  %M=multi;P=pano; F=other
        pick_idx=[multi_sel_shuffle ; pick_pano ; pick_fillers]  ;
        case 'PMF';  %M=multi;P=pano; O=other
        pick_idx=[pick_pano ; multi_sel_shuffle ; pick_fillers]  ;
        case 'AsIs';  %M=multi;P=pano; O=other
        LP=length(in_set.DB_props.Lanes_to_cover);
        pick_idx=1:LP;
    end

    if 0  %put all in order of brighness and ignore above
        selector=in_set.IM_props.Hue(pick_idx);
        [~,sortix]=(sort(selector)); sortix=flipud(sortix);
        pick_idx=pick_idx(sortix);   %sorted by 'selector'; 
    end 
   
   %% sorting per field property
   %pick_idx points to those entries that were chosen
   out_set=structAdapt_Nm_Im_Db(in_set,pick_idx);
   


    
    
   