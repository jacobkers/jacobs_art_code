

ontwerpen=[{'Synthetic Cell'},{'Arikok'},{'Skuytevaert'},{'Jupiter'}, {'Dag en nacht_doorloop'}, {'Cyclomania'} , {'Alu4M'}, {'Alu6M'},{'CarlDenig_doorloop'}];

ontwerpen=[ {'Alu4M'} ];

for oidx=1:length(ontwerpen)
    ontwerp=ontwerpen{oidx};
    A010_Wielmaker_bereken_maten(ontwerp);
end