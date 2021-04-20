function [impropsout,ArtDesign]=SortPicList(improps,ArtDesign);
%sort &select the picture list by a selection criterium 
    Nmulti=ArtDesign.Nmulti;
    Npano=ArtDesign.Npano;
    Nfillers=ArtDesign.Nfillers;   
    MSkips=ArtDesign.MSkips;        %randomly 'decimated' designs; 0=full
    PSkips=ArtDesign.PSkips;        %randomly 'decimated' designs; 0=full  
    FSkips=ArtDesign.FSkips;        %randomly 'decimated' designs; 0=full            

    %1) Get multi-lanes; shuffle them
    multi_sel=find(improps.lanes>1);
    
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
        [vals,sortidx]=sort(improps.lanes(multi_sel), 'descend');
        multi_sel_shuffle=multi_sel(sortidx);
    end
     
     if MSkips>1;
        multi_sel_shuffle=multi_sel_shuffle(1:MSkips:length(multi_sel_shuffle));
    end
    ArtDesign.Nmulti=length(multi_sel_shuffle);
    
    %improps.names(multi_sel)
    %improps.names(multi_sel_shuffle)
    
    %2) Get random pick from panos, but not necesarily all
    panos=find(improps.lanes==1&improps.aspectratios>5);  %panoramic pictures
    Npano=min([Npano length(panos)]);
    pick_pano=[];
    while length(pick_pano)<Npano;
        i0=randi(length(panos));  %pick an index
        idx=panos(i0); 
        alreadypicked=find(pick_pano==idx);
        if isempty(alreadypicked)
            pick_pano=[pick_pano ; idx];
        end
    end   
    if 0
        selector=improps.aspectratios(pick_pano);
        selector=improps.Hue(pick_pano);
        [~,sortix]=(sort(selector)); sortix=flipud(sortix);
        pick_pano=pick_pano(sortix);   %sorted by 'selector';   
    end
    if PSkips>1;
        pick_pano=pick_pano(1:PSkips:length(pick_pano));
    end
    ArtDesign.Npano=length(pick_pano);
 
    %3) Get random pick from short ones ('fillers',
    
    fillers=find(improps.lanes==1);  %small pictures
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
    selector=improps.aspectratios(pick_fillers);
    [~,sortix]=(sort(selector)); sortix=flipud(sortix);
    pick_fillers=pick_fillers(sortix);   %sorted by 'selector'; 
    
     if FSkips>1;
        pick_fillers=pick_fillers(1:FSkips:length(pick_fillers));
    end
    ArtDesign.Nfillers=length(pick_fillers);

    
    switch ArtDesign.place_order
        case 'MPF';  %M=multi;P=pano; F=other
        totalsel=[multi_sel_shuffle ; pick_pano ; pick_fillers]  ;
        case 'PMF';  %M=multi;P=pano; O=other
        totalsel=[pick_pano ; multi_sel_shuffle ; pick_fillers]  ;
    end
    %all multilanes shuffled, 
    %random pick panos  long to short
    %fillers fixed number , shuffled
    
    if 0  %put all in order of brighness and ignore above
        selector=improps.Hue(totalsel);
        [~,sortix]=(sort(selector)); sortix=flipud(sortix);
        totalsel=totalsel(sortix);   %sorted by 'selector'; 
    end 
    

    impropsout.names=improps.names(totalsel);
    impropsout.lanes=improps.lanes(totalsel);
    impropsout.widths=improps.widths(totalsel);;
    impropsout.heights=improps.heights(totalsel);
    impropsout.aspectratios=improps.aspectratios(totalsel);
    impropsout.Red=improps.Red(totalsel);
    impropsout.Green=improps.Green(totalsel);
    impropsout.Blue=improps.Blue(totalsel);
    impropsout.Hue=improps.Hue(totalsel);

    impropsout.Red_Lo=improps.Red_Lo(totalsel);
    impropsout.Red_Hi=improps.Red_Hi(totalsel);
    impropsout.Green_Lo=improps.Green_Lo(totalsel);
    impropsout.Green_Hi=improps.Green_Hi(totalsel);
    impropsout.Blue_Lo=improps.Blue_Lo(totalsel);
    impropsout.Blue_Hi=improps.Blue_Hi(totalsel);
    
    
   