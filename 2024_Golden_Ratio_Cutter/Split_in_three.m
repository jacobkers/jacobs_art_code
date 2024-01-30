function area_triplex=Split_in_three(area,split_vector)
%split a golden-ratio square (SQ) 2 in 2 parallel golden ratio recangles
%(GR) and one smaller square.
%all in phi-notation
%Jacob, 2024

ax1=[1,2];
shf=[0 1];  %note: 0 is later replaced by NaN
%init:
area_triplex(1)=area;
area_triplex(2)=area;
area_triplex(3)=area;
L0=area.w_h_phi(1);  %square size in units of phi 
co_sh=[NaN L0-2];    %the short cut options
co_lo=[NaN L0-1];    %the long cut options
%% translate vector in actions:
%pick index of short ax for GR1 and GR2:
where_shortax1=(ax1==split_vector(1));             
where_longax1=(ax1~=split_vector(1));       
%find axes:
ax_idx_short=find(where_shortax1==1);
ax_idx_long=find(where_longax1==1);
%number of phi terms per axis:
n_terms_shortax=length(find(~isnan(area.xy_phi(ax_idx_short,:))));
n_terms_longax=length(find(~isnan(area.xy_phi(ax_idx_long,:))));
%set axis shifts for GR1, GR2, SQ
shortax1_sh=co_sh(split_vector(2)==shf) ;
shortax2_sh=co_lo(split_vector(2)~=shf) ;
longax2_sh=co_sh(split_vector(3)==shf);
shortax3_sh=shortax2_sh ;
longax3_sh=co_lo(split_vector(3)~=shf);
%% define the three sub-areas:
%GR rectangle large
area_triplex(1).is_SQ=0;
area_triplex(1).is_landscape=(split_vector(1)==2);
area_triplex(1).w_h_phi(where_shortax1)=L0-1;
area_triplex(1).w_h_phi(where_longax1)=L0;
area_triplex(1).xy_phi(ax_idx_short, n_terms_shortax+1)=shortax1_sh; 
%GR2_small_portrait
area_triplex(2).is_SQ=0;
area_triplex(2).is_landscape=(split_vector(1)==2);
area_triplex(2).w_h_phi(where_shortax1)=L0-2;
area_triplex(2).w_h_phi(where_longax1)=L0-1;
area_triplex(2).xy_phi(ax_idx_short, n_terms_shortax+1)=shortax2_sh; 
area_triplex(2).xy_phi(ax_idx_long, n_terms_longax+1)=longax2_sh; 
%SQ_small square
area_triplex(3).is_SQ=1;
area_triplex(3).is_landscape=[];
area_triplex(3).w_h_phi(where_shortax1)=L0-2;
area_triplex(3).w_h_phi(where_longax1)=L0-2;
area_triplex(3).xy_phi(ax_idx_short, n_terms_shortax+1)=shortax3_sh; 
area_triplex(3).xy_phi(ax_idx_long, n_terms_longax+1)=longax3_sh; 


