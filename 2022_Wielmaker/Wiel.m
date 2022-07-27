function Wiel
%functie om cirkel-lijst uit te rekenen
%Jacob Kers 2022
clc;
close all;

wiel.rim=10; %mm
wiel.N_stok=8;
wiel.L_stok=500;  %mm
wiel.omtrek=wiel.N_stok*wiel.L_stok;
wiel.R0=wiel.omtrek/2/pi;
wiel.diameter=2*wiel.R0;
wiel.tussenruimte=20;
wiel.zijruimte=50;
wiel.zoom_buisjes=50;
wiel.zoom_bovenonder=15;

N_full_blokslots=((wiel.N_stok/4)*2)-1;
anglepersstrook=360/wiel.N_stok/2;
radsperstrook=anglepersstrook*pi/180;

hoogte(1)=wiel.R0*sin(radsperstrook/2);
lengte(1)=2*wiel.R0*cos(radsperstrook/2);
for ii=1:N_full_blokslots
    hoogte(ii+1)=wiel.R0*sin(radsperstrook/2+ii*radsperstrook);
    lengte(ii+1)=2*wiel.R0*cos(radsperstrook/2+ii*radsperstrook);
end

stroken_ruimte_H=([fliplr(diff(hoogte)) 2*hoogte(1) diff(hoogte)]');
stroken_gestikt_H=stroken_ruimte_H-wiel.tussenruimte;
stroken_te_snijden_H=stroken_gestikt_H+2*wiel.zoom_bovenonder;

stroken_ruimte_L=([fliplr((lengte))  lengte(2:end)]');
stroken_gestikt_L=stroken_ruimte_L-2*wiel.zijruimte;  %vanaf bovenblok
stroken_te_snijden_L=stroken_gestikt_L+2*wiel.zoom_buisjes;



snijplan_lengte_hoogte_mm=round([stroken_te_snijden_L stroken_te_snijden_H]);
wiel.snijplan_lengtes_mm=(snijplan_lengte_hoogte_mm(:,1))';
wiel.snijplan_hoogtes_mm=(snijplan_lengte_hoogte_mm(:,2))';


%% bouw beeld
%ring
rr=round(2*wiel.R0*1.2);
template_im=zeros(rr,rr)+1;
[XX,YY]=meshgrid(1:rr, 1:rr);
RR=((XX-rr/2).^2+((YY-rr/2).^2)).^0.5;
sel=find((RR<wiel.R0+wiel.rim/2) & (RR>wiel.R0-wiel.rim/2));
template_im(sel)=0;
figure;
pcolor(template_im); colormap bone; shading flat; axis equal; axis tight
hold on;
title([num2str(wiel.N_stok), ' stokken']);


%verbindingen
a0=0;
for ix=1:wiel.N_stok
    ai=a0+(ix-1)*radsperstrook*2;
    busje_x=rr/2+wiel.R0*cos(ai);
    busje_y=rr/2+wiel.R0*sin(ai);
    plot(busje_x,busje_y, 'ksq', 'MarkerSize', 4, 'MarkerFaceColor', 'y');
end

%blokjes
a0=radsperstrook/2;
for ix=1:2*wiel.N_stok
    ai=a0+(ix-1)*radsperstrook;
    blokje_x=rr/2+wiel.R0*cos(ai);
    blokje_y=rr/2+wiel.R0*sin(ai);
    plot(blokje_x,blokje_y, 'ko', 'MarkerSize', 5,'MarkerFaceColor', 'w');
end

%stroken
x_R=rr/2+lengte(1)/2-wiel.zijruimte;
x_L=rr/2-lengte(1)/2+wiel.zijruimte;
y_T=rr/2+hoogte(1)-wiel.tussenruimte/2;
y_B1=rr/2-hoogte(1)+wiel.tussenruimte/2;
plot_rectangle(x_R, x_L, y_T,y_B1);

%top row
for ii=2:N_full_blokslots+1
    x_R=rr/2+lengte(ii)/2-wiel.zijruimte;
    x_L=rr/2-lengte(ii)/2+wiel.zijruimte;
    y_T1=rr/2+(hoogte(ii)-wiel.tussenruimte/2);
    y_B1=rr/2+(hoogte(ii-1)+wiel.tussenruimte/2);
    y_T2=rr/2-(hoogte(ii)-wiel.tussenruimte/2);
    y_B2=rr/2-(hoogte(ii-1)+wiel.tussenruimte/2);
    plot_rectangle(x_R, x_L, y_T1,y_B1);
    plot_rectangle(x_R, x_L, y_T2,y_B2);
end

wiel
snijplan_lengte_hoogte_mm

function plot_rectangle(x_R, x_L, y_T, y_B)
plot([x_L x_L],[y_B y_T], 'r-');
plot([x_L x_R],[y_T y_T], 'r-');
plot([x_R x_R],[y_B y_T], 'r-');
plot([x_R x_L],[y_B y_B], 'r-');



 