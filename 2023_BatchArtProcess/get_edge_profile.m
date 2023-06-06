function OutPrf=get_edge_profile(InArea,dims,odr);
Prfsmz=smooth(mean(InArea,dims),15);  %pad left
axz=(1:length(Prfsmz))';
OutPrf=polyval(polyfit(axz,Prfsmz,odr),axz);
dum=1;