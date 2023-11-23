

ontwerpen=[{'Arikok'},{'Skuytevaert'},{'Jupiter'}, {'Dag en nacht'}, {'Cyclomania'} , {'Alu4M'}, {'Alu6M'}];

ontwerpen=[{'Arikok_var'}];

for oidx=1:length(ontwerpen)
    ontwerp=ontwerpen{oidx};
    A010_Wielmaker_bereken_maten(ontwerp);
end