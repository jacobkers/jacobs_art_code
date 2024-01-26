function GoldenRatio_2024

close all;
phi=(1+5^0.5)/2;
unit_size=290;  %translate to non-unitary size (such as mm A4)
depth=11;  %maximum power of phi to consider
max_areas=100;
x_phi_list=NaN*zeros(max_areas,depth);; %sums of phi^-n; [.. + .. +..] etc
y_phi_list=NaN*zeros(max_areas,depth);
w_phi_list=NaN*zeros(max_areas,1); %powers of phi
h_phi_list=NaN*zeros(max_areas,1); %powers of phi

%set up 
x_phi_list(1,1)=0;
y_phi_list(1,1)=0;
w_phi_list(1)=0;
h_phi_list(1)=-1;
%2nd, 
x_phi_list(2,1:2)=[0, -1];
y_phi_list(2,1)=[0];
w_phi_list(2)=-2;
h_phi_list(2)=-1;
 
%3rd
x_phi_list(3,1:2)=[0, -1];
y_phi_list(3,1)=[0];
w_phi_list(3)=-2;
h_phi_list(3)=-3;
% 
%4rd
x_phi_list(4,1:2)=[0, -1];
y_phi_list(4,1)=[0];
w_phi_list(4)=-4;
h_phi_list(4)=-3;


%5
x_phi_list(5,1:2)=[0, -1];
y_phi_list(5,1:2)=[0,-4];
w_phi_list(5)=-4;
h_phi_list(5)=-5;

%5-sq
x_phi_list(6,1:2)=[0, -1];
y_phi_list(6,1:1)=[0];
w_phi_list(6)=-4;
h_phi_list(6)=-4;

figure; 
plot(0,0); axis equal, hold on;

N_areas=length(find(~isnan(w_phi_list)));
for idx=1:N_areas
    x_phi=x_phi_list(idx,:);  x_phi=x_phi(~isnan(x_phi));
    y_phi=y_phi_list(idx,:);  y_phi=y_phi(~isnan(y_phi));
    w_phi=w_phi_list(idx);
    h_phi=h_phi_list(idx);
    [x_L,y_B,width,height]=translate_ID(phi, x_phi, y_phi,w_phi,h_phi);
    draw_rectangle(x_L,y_B,width,height);
end


function [x0,y0,width,height]=translate_ID(phi, x_phi, y_phi,w_phi,h_phi);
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