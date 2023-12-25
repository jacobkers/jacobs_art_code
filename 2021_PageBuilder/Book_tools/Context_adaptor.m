function art_entries=Context_adaptor(art_entries,initval)

ref_num=datenum('2023_01_15','yyyy_mm_dd',1900);
date_num=datenum(art_entries.Date,'yyyy_mm_dd',1900);
sel=find(date_num>=ref_num);
art_entries.Context(sel)={'VERS'};
dum=1;