function workset=worksetAdapt(workset,initval,ArtDesign,action,runsettings)
     %set up lists of images to build pages for a catalogue or artwork
     switch action
        case 'flush only_deco-hand'
            %if only decorations are left at the beginning of the page, 
            % there is no need to place these. This will effectively end a
            % chapter at a full page
            if ~isempty(workset.not_placed.IM_props)
                leftover_types_inhand=unique(workset.not_placed.IM_props.types);
            else
                leftover_types_inhand={'none'};
            end
            if ~isempty(workset.stock.IM_props)
                leftover_types_instock=unique(workset.stock.IM_props.types);
            else
                leftover_types_instock={'none'};
            end
            if strcmp(leftover_types_inhand, 'D') & ...
               strcmp(leftover_types_instock, 'D')
                workset.not_placed.NameList=[];
                workset.not_placed.IM_props=[];
                workset.not_placed.IM_field=[];
                workset.not_placed.DB_props=[]; 
                workset.to_place.NameList=[];
                workset.to_place.IM_props=[];
                workset.to_place.IM_field=[];
                workset.to_place.DB_props=[];
                workset.stock.NameList=[];
                workset.stock.IM_props=[];
                workset.stock.IM_field=[];
                workset.stock.DB_props=[];   
            end
                                 
        case 'pick hand'
            L_hs=initval.artdesign.handsize;
            L_st=length(workset.stock.NameList);  %stock available
            L_up=length(workset.not_placed.NameList);
            L_pc=max([0 (L_hs-L_up)]);  %stock we need (can be 0)            
            if L_pc>0
                Lmax=min([L_st, L_pc]);  %how much to get from stock
                hand_ix=(1:Lmax)';
                stock_ix=(Lmax+1:L_st)';
                %pick new hand and stock:
                workset.hand=structAdapt_Nm_Im_Db(workset.stock,hand_ix);
                workset.stock=structAdapt_Nm_Im_Db(workset.stock,stock_ix);
            end
         case 'shuffle hand'
             workset.hand=NameShuffle(workset.hand, ArtDesign);
         case 'build what to place'
             workset.to_place=structConcat_Nm_Im_Db(workset.not_placed,workset.hand);
         case  'store placed/not_placed'
             workset.placed=structAdapt_Nm_Im_Db(workset.to_place,runsettings.placed);
             workset.not_placed=structAdapt_Nm_Im_Db(workset.to_place,runsettings.not_placed);
     end
    dum=1;