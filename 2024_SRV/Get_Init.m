function initval=Get_Init(FileName)

%defaults:
initval.inpath=[pwd '\input'];
initval.outpath=[pwd '\output'];
initval.minsize=100; %smaller areas will not be splitted
initval.maxarea=180000; %larger areas will be splitted
initval.maxaspectratio=200; %longer areas will be splitted
initval.blackline=1;
initval.crudeness=40;  %The higher, the cruder
initval.k1=1;   %relative weight of aspect ratio to brightness
initval.k2=2;   %relative weight of color to brightness
initval.modus='auto';
initval.precooked=1; %if directory is already analyzed (user input)Name
%overrides:
switch FileName
    case 'dum.jpeg'
        dum=1
end

