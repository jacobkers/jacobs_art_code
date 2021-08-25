function datename=clean_date(datename);
%remove specific words from name
if nargin<1
    datename= '2010_00_00';
end
rmWords=[{'00_00'},{'_00'}];
rpWords=[{'01_01'},{'_01'}]; 

Lw=length(rmWords);
for ii=1:Lw
    rm_pattern=char(rmWords{ii}); 
    L_rm=length(rm_pattern);
    rp_pattern= char(rpWords{ii}); 
    L_rp=length(rm_pattern);
    k = strfind(datename,rm_pattern);
    if ~isempty(k)
        if k>1
            datename=[datename(1:k-1) rp_pattern datename(k+L_rm:end)];
        else
            datename=[rp_pattern datename(k+L_rm+1:end)];
        end
    end   
end

    dum=1;   