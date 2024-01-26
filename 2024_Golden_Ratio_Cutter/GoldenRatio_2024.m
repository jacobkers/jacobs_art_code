function GoldenRatio_2024

close all;
phi=(1+5^0.5)/2;
unit_size=290;  %translate to non-unitary size (such as mm A4)
depth=11;  %maximum power of phi to consider
max_areas=100;
x_phi_list=NaN*zeros(1,depth);; %sums of phi^-n; [.. + .. +..] etc
y_phi_list=NaN*zeros(1,depth);
w_h_phi_list=NaN*zeros(1,2); %powers of phi

%set up 
x_phi_list(1,1)=0;
y_phi_list(1,1)=0;
w_h_phi_list(1,:)=[0, -1];

N_areas=length(w_h_phi_list(:,1));
for idx=1:length(N_areas)   
    %diagnosis:
    [L_phi,long_ax]=max(w_h_phi_list(idx,:));
    
    is_SQ=(w_h_phi_list(idx,1)==w_h_phi_list(idx,2));  %square
    
    %pick an area: 
    area.x_phi=x_phi_list(idx,:);
    area.y_phi=y_phi_list(idx,:);
    area.w_h_phi=w_h_phi_list(idx,:);

    if ~is_SQ, area_duplex=Split_in_two(area,1); end  %long cut
    
end
   

figure; 
plot(0,0); axis equal, hold on;

for idx=1:N_areas
    x_phi=x_phi_list(idx,:); 
    y_phi=y_phi_list(idx,:); 
    w_phi=w_h_phi_list(idx,1);
    h_phi=w_h_phi_list(idx,2);
    [x_L,y_B,width,height]=translate_ID(phi, x_phi, y_phi,w_phi,h_phi);
    draw_rectangle(x_L,y_B,width,height);
end


function [x0,y0,width,height]=translate_ID(phi, x_phi, y_phi,w_phi,h_phi);
x_phi=x_phi(~isnan(x_phi));
y_phi=y_phi(~isnan(y_phi));
x0=-1;
y0=-1;
for ii=1:length(x_phi)
    x0=x0+phi^x_phi(ii);
end
for ii=1:length(y_phi)
    y0=y0+phi^y_phi(ii);
end
width=phi^w_phi;
height=phi^h_phi;


function draw_rectangle(x_L,y_B,width,height);
x_R=x_L+width;
y_T=y_B+height;
Lw=1;
plot([x_L x_L],[y_B y_T], 'k-','LineWidth', Lw);
plot([x_L x_R],[y_T y_T], 'k-','LineWidth', Lw);
plot([x_R x_R],[y_B y_T], 'k-', 'LineWidth', Lw);
plot([x_R x_L],[y_B y_B], 'k-', 'LineWidth', Lw);

function area_duplex=Split_in_two(area,long_cut)
%split a rectangle in two, golden ratio-style 
is_landscape=(area.w_h_phi(1)>area.w_h_phi(2)) ;          %else portrait
n_terms_x=length(find(~isnan(area.x_phi)));
n_terms_y=length(find(~isnan(area.y_phi)))
if is_landscape & long_cut
    area_duplex.w_h_phi=[[area.w_h_phi(1)-1,area.w_h_phi(2)];       %SQ
                         [area.w_h_phi(1)-2,area.w_h_phi(2)]];      %GR
    area_duplex.x_phi=[area.x_phi; area.x_phi];  %set up
    area_duplex.x_phi(2,n_terms_x+1)=-1;  %adapt second area x-coordinate
end
if ~is_landscape & long_cut
    area_duplex.w_h_phi=[[area.w_h_phi(1),area.w_h_phi(2)-1];       %SQ
                         [area.w_h_phi(1),area.w_h_phi(2)-2]];      %GR
    area_duplex.x_phi=[area.x_phi; area.x_phi];
                      
end
if is_landscape & ~long_cut
    area_duplex.w_h_phi=[[area.w_h_phi(1)-2,area.w_h_phi(2)];       %GR
                         [area.w_h_phi(1)-1,area.w_h_phi(2)]];      %SQ      
end
if ~is_landscape & ~long_cut
    area_duplex.w_h_phi=[[area.w_h_phi(1),area.w_h_phi(2)-2];       %GR
                         [area.w_h_phi(1),area.w_h_phi(2)-1]];      %SQ      
end
    
dum=1;


