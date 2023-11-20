function [try_lanes, N_cor]=shrink_art_sel_related(try_lanes, shrink_art_sel, NameList, TypeList, extra_type)
        %this function looks for similar named extras in the placement list
        %and adpts their visible size
        Ls=length(shrink_art_sel);
        N_cor=0;
        for ii=1:Ls
            idx=shrink_art_sel(ii);
            thisname_jpg=NameList{ii};
            thistype=TypeList{ii};
            this_try_lane=try_lanes(ii);
            if ~ strcmp(thistype,'L')
                artname=thisname_jpg(1:end-4);
                locname_idx=find(contains(NameList, artname) & (strcmp(TypeList,extra_type))==1);
                if ~isempty(locname_idx)
                    if this_try_lane < 1
                        try_lanes(locname_idx)=this_try_lane*2;  %co_shrink
                        N_cor=N_cor+1;
                    end 
                end
            end
        end
        