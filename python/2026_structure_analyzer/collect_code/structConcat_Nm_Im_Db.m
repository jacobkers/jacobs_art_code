function out_set=structConcat_Nm_Im_Db(in_setA,in_setB);
%sorting per field property
   out_set.NameList=[in_setA.NameList; in_setB.NameList];
   out_set.IM_field=structConcat(in_setA.IM_field, in_setB.IM_field); 
   out_set.IM_props=structConcat(in_setA.IM_props, in_setB.IM_props); 
   out_set.DB_props=structConcat(in_setA.DB_props, in_setB.DB_props);