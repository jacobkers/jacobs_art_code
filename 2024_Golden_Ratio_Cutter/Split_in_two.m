function area_duplex=Split_in_two(area,split_vector)
%split a golden-ratio rectangle (GR) in a square and a smaller GR
%all in phi-notation
%Jacob, 2024

%split a golden-ratio square (SQ) 2 in 2 parallel golden ratio recangles
%(GR) and one smaller square.
%all in phi-notation
%Jacob, 2024

ax1=[1,2];
shf=[0 1]; 
%init:
area_duplex(1)=area;
area_duplex(2)=area;
L0=max(area.w_h_phi);  % size in units of phi 
co_sh=[NaN L0-2];
co_lo=[NaN L0-1];

%% translate vector in actions:
%pick index of short ax for GR1 and GR2:
if area.is_landscape==1
       where_shortax1=[0 1];
       where_longax1=[1 0];      
else
       where_shortax1=[1 0];
       where_longax1=[0 1];   
end
%axis index:
ax_idx_short=find(where_shortax1==1);
ax_idx_long=find(where_longax1==1);
%number of phi terms per axis:
n_terms_shortax=length(find(~isnan(area.xy_phi(ax_idx_short,:))));
n_terms_longax=length(find(~isnan(area.xy_phi(ax_idx_long,:))));
%set axis shifts for GR1, GR2, SQ
longax1_shift=co_sh(split_vector==shf);   %NaN or -2
longax2_shift=co_lo(split_vector~=shf); 
%define the two sub-areas:
%SQ_square
area_duplex(1).is_SQ=1;
area_duplex(1).is_landscape=[];
area_duplex(1).w_h_phi(ax_idx_short)=L0-1;
area_duplex(1).w_h_phi(ax_idx_long)=L0-1; 
area_duplex(1).xy_phi(ax_idx_long,n_terms_longax+1)=longax1_shift ;
%GR rectangle 
area_duplex(2).is_SQ=0;
area_duplex(2).is_landscape=~area.is_landscape; %it flips
area_duplex(2).w_h_phi(ax_idx_short)=L0-1;
area_duplex(2).w_h_phi(ax_idx_long)=L0-2;
area_duplex(2).xy_phi(ax_idx_long, n_terms_longax+1)=longax2_shift; 

