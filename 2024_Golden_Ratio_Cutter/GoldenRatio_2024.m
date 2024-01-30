function GoldenRatio_2024
close all;
phi=(1+5^0.5)/2;
unit_size=290;  %translate to non-unitary size (such as mm A4)
max_depth=-10;   % power of phi
max_areas=300;
%% set up first elemant:
Areas(1)=Init_area;
Areas(1).xy_phi(:,1)=[0; 0];
Areas(1).w_h_phi=[0,0];
Areas(1).is_SQ=1;
if ~Areas(1).is_SQ
    Areas(1).is_landscape=(Areas(1).w_h_phi(1)>Areas(1).w_h_phi(2));
else
     Areas(1).is_landscape=[];
end

%% expand the list of areas
stop_it=0; 
while ~stop_it     
    new_Areas=Init_area;
    new_counter=0;
    [~,N_areas]=size(Areas);
    %disp(N_areas);
    for ai=1:N_areas 
        area=Areas(ai);
        new_multiplet=area; 
        okay2split=check_split(area,max_depth);
        if okay2split
            if ~ area.is_SQ
                longcut=round(rand(1));
                new_multiplet=Split_in_two(area,longcut);  %1=long cut yes
            else 
                vector=[1+round(rand(1)) round(rand(1)) round(rand(1))];  %shortax1,shift2,shift3
                new_multiplet=Split_in_three(area,vector);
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

%% calculate true sizes areas and show
figure;
plot(0,0); axis equal, hold on;
[~,N_areas]=size(Areas);
for ai=1:N_areas
    area=Areas(ai);
    [x_L,y_B,width,height]=translate_ID(phi, area);
    draw_rectangle(x_L,y_B,width,height);
end

function Areas_def=Init_area
%set up area list:
init_depth=10;  %maximum power of phi to consider (can expand)
Areas_def=struct('w_h_phi',[]);
Areas_def.xy_phi=NaN*zeros(2,init_depth); %sums of phi^-n; [.. + .. +..] etc
Areas_def.w_h_phi=[];
Areas_def.is_SQ=[];
Areas_def.is_landscape=[];

function [x0,y0,width,height]=translate_ID(phi,area);
%calculate real values from expressions(phi)
w_phi=area.w_h_phi(1);
h_phi=area.w_h_phi(2);
%clean:
x_phi=area.xy_phi(1,~isnan(area.xy_phi(1,:)));
y_phi=area.xy_phi(2,~isnan(area.xy_phi(2,:)));
x_phi=x_phi((x_phi~=0));
y_phi=y_phi((y_phi~=0));
%sum poers of phi:
x0=0;
y0=0;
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
axis tight

function okay2split=check_split(area, max_depth);
    %check various limits
    depth=min(area.w_h_phi);
    too_deep=depth<=max_depth;
    okay2split=~too_deep;

