function OutPrf=get_edge_profile(InArea,dims,odr,padval);
Prfsmz=smooth(mean(InArea,dims),15);  %pad left
axz=(1:length(Prfsmz))';
OutPrf=polyval(polyfit(axz,Prfsmz,odr),axz);
if nargin>3
    OutPrf=0*OutPrf+padval;
end
dum=1;