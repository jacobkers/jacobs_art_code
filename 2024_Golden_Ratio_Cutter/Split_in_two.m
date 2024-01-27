function area_duplex=Split_in_two(area,long_cut)
%split a golden-ratio rectangle (GR) in a square and a smaller GR
%all in phi-notation
%Jacob, 2024

area_duplex(1)=area;
area_duplex(2)=area;
%split a rectangle in two, golden ratio-style 
n_terms_x=length(find(~isnan(area.x_phi)));
n_terms_y=length(find(~isnan(area.y_phi)));

if area.is_landscape && long_cut  %1
    L_cut=area.w_h_phi(2);  %new length in units of phi
    %SQ
    area_duplex(1).is_SQ=1;
    area_duplex(1).is_landscape=[];
    area_duplex(1).w_h_phi=[L_cut,L_cut];           
    %GR_portrait
    area_duplex(2).is_SQ=0;
    area_duplex(2).is_landscape=0;
    area_duplex(2).w_h_phi=[L_cut-1,L_cut]; 
    area_duplex(2).x_phi(n_terms_x+1)=L_cut;           % [*]
            %[*] adapt second area x-coordinate with length or first area
end
if ~area.is_landscape && long_cut   %2                              
    L_cut=area.w_h_phi(1);  %new length in units of phi
    %SQ
    area_duplex(1).is_SQ=1;
    area_duplex(1).is_landscape=[];
    area_duplex(1).w_h_phi=[L_cut,L_cut];           
    %GR_landscape
    area_duplex(2).is_SQ=0;
    area_duplex(2).is_landscape=1;
    area_duplex(2).w_h_phi=[L_cut,L_cut-1]; 
    area_duplex(2).y_phi(n_terms_y+1)=L_cut;           % [*]
            %[*] adapt second area x-coordinate with length or first area 
end
if area.is_landscape && ~long_cut     %3                            
    L_cut=area.w_h_phi(2)-1;  %new length in units of phi              
    %GR_portrait
    area_duplex(1).is_SQ=0;
    area_duplex(1).is_landscape=0;
    area_duplex(1).w_h_phi=[L_cut,L_cut+1]; 
    %SQ
    area_duplex(2).is_SQ=1;
    area_duplex(2).is_landscape=[];
    area_duplex(2).w_h_phi=[L_cut+1,L_cut+1]; 
    area_duplex(2).x_phi(n_terms_x+1)=L_cut;           % [*]
            %[*] adapt second area x-coordinate with length or first area
end
if ~area.is_landscape && ~long_cut                            
    L_cut=area.w_h_phi(1)-1;  %new length in units of phi              
    %GR_portrait
    area_duplex(1).is_SQ=0;
    area_duplex(1).is_landscape=1;
    area_duplex(1).w_h_phi=[L_cut+1,L_cut]; 
    %SQ
    area_duplex(2).is_SQ=1;
    area_duplex(2).is_landscape=[];
    area_duplex(2).w_h_phi=[L_cut+1,L_cut+1]; 
    area_duplex(2).y_phi(n_terms_y+1)=L_cut;           % [*]
            %[*] adapt second area x-coordinate with length or first area
end  