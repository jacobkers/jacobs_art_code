function annot=buildAnnotation(imno,pgi,DB_props_thisim,IM_props_thisim);

annot_pg_imno=[num2str(pgi),'.',num2str(imno)];
if isfield(IM_props_thisim, 'paragraph_numbers')
    annot_story= [num2str(IM_props_thisim.paragraph_numbers),'.',char(IM_props_thisim.paragraph_titles)]; 
else
    annot_story=[];
end

annot=[annot_story,' ',annot_pg_imno];
dum=1;