function GoldenRatio_2024
close all;
phi=(1+5^0.5)/2;
unit_size=290;  %translate to non-unitary size (such as mm A4)

max_areas=100;
%% set up first elemant:
Areas(1)=Init_area;
Areas(1).x_phi(1)=0;
Areas(1).y_phi(1)=0;
Areas(1).w_h_phi=[0,-1];
Areas(1).is_SQ=0;
Areas(1).is_landscape=1;

stop_it=0; 
while ~stop_it     
    new_Areas=Init_area;
    new_counter=0;
    [~,N_areas]=size(Areas);
    %disp(N_areas);
    for ai=1:N_areas 
        area=Areas(ai);
        new_multiplet=area; 
        okay2split=check_split(area);
        if okay2split
            if ~ area.is_SQ
                longcut=round(rand(1));
                new_multiplet=Split_in_two(area,longcut);  %1=long cut yes
            end          
        end
        %append to area list:
        [~,n_areas]=size(new_multiplet);
        for nai=1:n_areas
            new_counter=new_counter+1;
            new_Areas(new_counter)=new_multiplet(nai);
        end                                 
    end  
    %compare old and new:
    [~,N_new_areas]=size(new_Areas);
    [~,N_areas]=size(Areas);    
    %limit or no change
    if N_areas>=max_areas | N_new_areas==N_areas
        stop_it=1; 
    else
        Areas=new_Areas;
    end
end
        
figure;
plot(0,0); axis equal, hold on;
[~,N_areas]=size(Areas);
for ai=1:N_areas
    area=Areas(ai);
    [x_L,y_B,width,height]=translate_ID(phi, area);
    draw_rectangle(x_L,y_B,width,height);
end

dum=1;

function Areas_def=Init_area
%set up area list:
init_depth=2;  %maximum power of phi to consider (can expand)
Areas_def=struct('w_h_phi',[]);
Areas_def.x_phi=NaN*zeros(1,init_depth); %sums of phi^-n; [.. + .. +..] etc
Areas_def.y_phi=NaN*zeros(1,init_depth);
Areas_def.w_h_phi=[];
Areas_def.is_SQ=[];
Areas_def.is_landscape=[];

function [x0,y0,width,height]=translate_ID(phi,area);
%calculate real values from expressions(phi)
x_phi=area.x_phi(~isnan(area.x_phi));
y_phi=area.y_phi(~isnan(area.y_phi));
w_phi=area.w_h_phi(1);
h_phi=area.w_h_phi(2);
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

function okay2split=check_split(area);
    %check various limits
    maxdepth=-8;
    depth=min(area.w_h_phi);
    too_deep=depth<=maxdepth;
    okay2split=~too_deep;

