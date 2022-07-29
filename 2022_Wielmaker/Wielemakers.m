function Wielemakers
%functie om cirkel-lijst uit te rekenen
%Jacob Kers 2022
clc;
close all;

wiel.rim=10; %mm
wiel.N_stok=8;
wiel.L_stok=600;  %mm
wiel.omtrek=wiel.N_stok*wiel.L_stok;
wiel.R0=wiel.omtrek/2/pi;
wiel.diameter=2*wiel.R0;
%doek
doek.tussenruimte=20;
doek.zijruimte=50;
doek.zoom_buisjes=50;
doek.zoom_bovenonder=15;
%metselkoord
koord_doek.lus_eenvinger=70;
koord_doek.lus_tweevingers=110;
koord_doek.stopknoop=10;
%2 mm zwart spankoord
koord_wiel.lus_eenvinger=70;
koord_wiel.lus_tweevingers=110;
koord_wiel.stopknoop=20;
koord_wiel.centrummarge=150;  %diameter van 'velg'
%spanners
spanners.spin_L=680;
spanners.spin_L_gerekt=760;

N_full_blokslots=((wiel.N_stok/4)*2)-1;  %N=mid+top
doek.N_stroken=(N_full_blokslots-1)*2+1;

anglepersstrook=360/wiel.N_stok/2;
radsperstrook=anglepersstrook*pi/180;

hoogte(1)=wiel.R0*sin(radsperstrook/2);
lengte(1)=2*wiel.R0*cos(radsperstrook/2);
for ii=1:N_full_blokslots
    hoogte(ii+1)=wiel.R0*sin(radsperstrook/2+ii*radsperstrook);
    lengte(ii+1)=2*wiel.R0*cos(radsperstrook/2+ii*radsperstrook);
end

stroken_ruimte_H=([fliplr(diff(hoogte)) 2*hoogte(1) diff(hoogte)]');
stroken_gestikt_H=stroken_ruimte_H-doek.tussenruimte;
stroken_te_snijden_H=stroken_gestikt_H+2*doek.zoom_bovenonder;

stroken_ruimte_L=([fliplr((lengte))  lengte(2:end)]');
stroken_gestikt_L=stroken_ruimte_L-2*doek.zijruimte;  %vanaf bovenblok
stroken_te_snijden_L=stroken_gestikt_L+2*doek.zoom_buisjes;

canvas_snijplan_lengte_hoogte_mm=round([stroken_te_snijden_L stroken_te_snijden_H]);
wiel.snijplan_lengtes_mm=(canvas_snijplan_lengte_hoogte_mm(:,1))';
wiel.snijplan_hoogtes_mm=(canvas_snijplan_lengte_hoogte_mm(:,2))';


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

%buisjes
a0=0;
for ix=1:wiel.N_stok
    busje.ai(ix)=a0+(ix-1)*radsperstrook*2;
    busje.x(ix)=rr/2+wiel.R0*cos(busje.ai(ix));
    busje.y(ix)=rr/2+wiel.R0*sin(busje.ai(ix));
    plot(busje.x,busje.y, 'ksq', 'MarkerSize', 4, 'MarkerFaceColor', 'y');
end

%blokjes
a0=radsperstrook/2;
for ix=1:2*wiel.N_stok
    blokje.ai(ix)=a0+(ix-1)*radsperstrook;
    blokje.x(ix)=rr/2+wiel.R0*cos(blokje.ai(ix));
    blokje.y(ix)=rr/2+wiel.R0*sin(blokje.ai(ix));
    plot(blokje.x,blokje.y, 'ko', 'MarkerSize', 5,'MarkerFaceColor', 'w');
end

%voorspanners
knoopextra=koord_wiel.lus_tweevingers+koord_wiel.stopknoop;
koord_wiel.werklengte=wiel.R0-koord_wiel.centrummarge/2;
koord_wiel.kniplengte=koord_wiel.werklengte+2*(knoopextra);
for ix=1:wiel.N_stok
    a=busje.ai(ix);
    x0=busje.x(ix);
    y0=busje.y(ix);
    x1=rr/2+(wiel.R0-koord_wiel.werklengte)*cos(busje.ai(ix));
    y1=rr/2+(wiel.R0-koord_wiel.werklengte)*sin(busje.ai(ix));
    plot([x0 x1],[y0 y1], 'k--', 'LineWidth', 1);
end

%midstrook
x_R=rr/2+lengte(1)/2-doek.zijruimte;
x_L=rr/2-lengte(1)/2+doek.zijruimte;
y_T=rr/2+hoogte(1)-doek.tussenruimte/2;
y_B1=rr/2-hoogte(1)+doek.tussenruimte/2;

%nodig: 
%wiel, blokje, hoekpunten, koord_doek, spanners
% blokje.ai(ix)  %hoek blokje 1 en 2 en halfway
%calc:
% bx_LT
% bx_LB
% by_LT
% by_LB
% bx_RT
% bx_RB
% by_RT
% by_RB
% spanx_L
% spany_L
% spanx_R
% spany_R

%hier blokjes xy toevoegen en koordlengte
plot_rectangle(x_R, x_L, y_T,y_B1);

%hoekpunten stroken boven-onder
for ii=2:N_full_blokslots+1
    x_R=rr/2+lengte(ii)/2-doek.zijruimte;
    x_L=rr/2-lengte(ii)/2+doek.zijruimte;
    %boven
    y_T1=rr/2+(hoogte(ii)-doek.tussenruimte/2);
    y_B1=rr/2+(hoogte(ii-1)+doek.tussenruimte/2);
    %onder
    y_T2=rr/2-(hoogte(ii)-doek.tussenruimte/2);
    y_B2=rr/2-(hoogte(ii-1)+doek.tussenruimte/2);
      
    plot_rectangle(x_R, x_L, y_T1,y_B1);
    plot_rectangle(x_R, x_L, y_T2,y_B2);
    
    %hier blokjes xy toevoegen en koordlengte
end


%lijnwerk

disp('wiel');
disp(wiel);
disp('doek');
disp(doek);
disp('koord_wiel');
disp(koord_wiel);
disp('koord_doek');
disp(koord_doek);
disp('spanners');
disp(spanners);
disp('canvas_snijplan_lengte_hoogte_mm');
disp(canvas_snijplan_lengte_hoogte_mm);

function plot_rectangle(x_R, x_L, y_T, y_B)
Lw=1;
plot([x_L x_L],[y_B y_T], 'r-','LineWidth', Lw);
plot([x_L x_R],[y_T y_T], 'r-','LineWidth', Lw);
plot([x_R x_R],[y_B y_T], 'r-', 'LineWidth', Lw);
plot([x_R x_L],[y_B y_B], 'r-', 'LineWidth', Lw);



 