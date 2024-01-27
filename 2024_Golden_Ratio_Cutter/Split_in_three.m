function area_triplex=Split_in_three(area,split_vector)
%split a golden-ratio square (SQ) 2 in 2 parallel golden ratio recangles
%(GR) and one smaller square.
%all in phi-notation
%Jacob, 2024

area_triplex(1)=area;
area_triplex(2)=area;
area_triplex(3)=area;
 
n_terms_x=length(find(~isnan(area.x_phi)));
n_terms_y=length(find(~isnan(area.y_phi)));

L_cut=area.w_h_phi(1)-1;  % in units of phi

if  all(split_vector==[1 1 1]) %start horizontal, cuts long, long    
    %GR large_portrait
    area_triplex(1).is_SQ=0;
    area_triplex(1).is_landscape=0;
    area_triplex(1).w_h_phi=[L_cut,L_cut+1];      
    %GR2_small_portrait
    area_triplex(2).is_SQ=0;
    area_triplex(2).is_landscape=0;
    area_triplex(2).w_h_phi=[L_cut-1,L_cut]; 
    area_triplex(2).x_phi(n_terms_x+1)=L_cut;           % [*]
    %SQ_small square
    area_triplex(3).is_SQ=1;
    area_triplex(3).is_landscape=[];
    area_triplex(3).w_h_phi=[L_cut-1,L_cut-1]; 
    area_triplex(3).x_phi(n_terms_x+1)=L_cut;
    area_triplex(3).y_phi(n_terms_y+1)=L_cut; 
end

if  all(split_vector==[1 1 0]) %start horizontal, cuts long, short    
    %GR large_portrait
    area_triplex(1).is_SQ=0;
    area_triplex(1).is_landscape=0;
    area_triplex(1).w_h_phi=[L_cut,L_cut+1];      
    %GR2_small_portrait
    area_triplex(2).is_SQ=0;
    area_triplex(2).is_landscape=0;
    area_triplex(2).w_h_phi=[L_cut-1,L_cut]; 
    area_triplex(2).x_phi(n_terms_x+1)=L_cut;        
    area_triplex(2).y_phi(n_terms_y+1)=L_cut-1; 
    %SQ_small square
    area_triplex(3).is_SQ=1;
    area_triplex(3).is_landscape=[];
    area_triplex(3).w_h_phi=[L_cut-1,L_cut-1]; 
    area_triplex(3).x_phi(n_terms_x+1)=L_cut;   
end 