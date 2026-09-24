function annot=buildAnnotation(imno,pgi,DB_props_thisim,IM_field_thisim,IM_props_thisim);

annot_pg_imno=['Fig.', num2str(pgi),'.',num2str(imno)];
if isfield(IM_props_thisim, 'paragraph_numbers')
    annot_story= ['H', num2str(IM_props_thisim.chapter_numbers),'.', num2str(IM_props_thisim.paragraph_numbers)]; 
else
    annot_story=[];
end
annot={[annot_pg_imno, '-', annot_story]};
dum=1;