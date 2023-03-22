function out_set=structAdapt_Nm_Im_Db(in_set,pick_idx);
%sorting per field property
   out_set.NameList=in_set.NameList(pick_idx);
   out_set.IM_field=structAdapt(in_set.IM_field, pick_idx); 
   out_set.IM_props=structAdapt(in_set.IM_props, pick_idx); 
   out_set.DB_props=structAdapt(in_set.DB_props, pick_idx);