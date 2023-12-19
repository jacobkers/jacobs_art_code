function List_dates_or_names_or_dirs

switch 1
    case 1, listing=dir('*.jpg');
    case 2, listing=dir('*_*');
end
LF=length(listing);
clc;
%for option=1:4
for option=2:2
    for ii=1:LF
        fname=listing(ii).name;
        switch option
        case 1,  to_list=fname(1:end-4);
        case 2,  to_list=fname;
        case 3,  to_list=fname(1:10);
        case 4,  to_list=fname(1:4);
        end   
        disp(to_list);
        
        dum=1;
    end
    disp(' ')
end