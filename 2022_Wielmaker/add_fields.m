function outfields=add_fields(infields, newfields)
%add fields to existing structure
outfields=infields;;
X = fieldnames(newfields);
for ii=1:length(X)
 fieldcontent=newfields.(X{ii});
 outfields.(X{ii})=fieldcontent;
end
dum=1;