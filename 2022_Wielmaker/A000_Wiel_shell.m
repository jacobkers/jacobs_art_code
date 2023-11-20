

ontwerpen=[{'Arikok'},{'Skuytevaert'},{'Jupiter'}, {'Dag en nacht'}, {'Cyclomania'} , {'Alu4M'}, {'Alu6M'}];

%ontwerpen=[{'Alu4M'}];

for oidx=1:length(ontwerpen)
    ontwerp=ontwerpen{oidx};
    A010_Wielmaker_bereken_maten(ontwerp);
end