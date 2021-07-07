function workset=worksetAdapt(workset,initval,ArtDesign,action,runsettings)
     %set up lists of images to build pages for a catalogue or artwork
     switch action
        case 'pick hand'
            L_hs=initval.handsize;
            L_st=length(workset.stock.NameList);  %stock available
            L_up=length(workset.not_placed.NameList);
            L_pc=max([0 (L_hs-L_up)]);  %stock we need (can be 0)
            
            if L_pc>0
                Lmax=min([L_st, L_pc]);  %how much to get from stock
                hand_ix=(1:Lmax)';
                stock_ix=(Lmax+1:L_st)';
                workset.hand=structAdapt_Nm_Im_Db(workset.stock,hand_ix);
                workset.stock=structAdapt_Nm_Im_Db(workset.stock,stock_ix);
            end
           dum=1;
         case 'shuffle hand'
             workset.hand=NameShuffle(workset.hand, ArtDesign);
         case 'build what to place'
             workset.to_place=structConcat_Nm_Im_Db(workset.not_placed,workset.hand);
         case  'store placed/not_placed'
             workset.placed=structAdapt_Nm_Im_Db(workset.to_place,runsettings.placed);
             workset.not_placed=structAdapt_Nm_Im_Db(workset.to_place,runsettings.not_placed);
     end
     if 0   
     %current stock
     workset.stock.NameList=NameList;
     workset.stock.IM_props=IM_props;
     workset.stock.DB_props=DB_props;
     %current hand (number picked from stock)
     workset.hand.NameList=[];
     workset.hand.IM_props=[];
     workset.hand.DB_props=[];
     %set that is going to be placed (inludes leftovers former round)
     workset.to_place.NameList=[];
     workset.to_place.IM_props=[];
     workset.to_place.DB_props=[];
     %succesfully placed, use for page building
     workset.placed.NameList=[];
     workset.placed.IM_props=[];
     workset.placed.DB_props=[];
     %not placed, use for next placing
     workset.not_placed.NameList=[];
     workset.not_placed.IM_props=[];
     workset.not_placed.DB_props=[];
     end