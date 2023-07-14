function Wielmaker
%JWJK_A:---------------------------------------------------
% ### Wielmaker
% description: functie om cirkel-lijst uit te rekenen
%    
% approach: gewoon geometrie plus wat rek-eigenschappen.    
%
% references: Jacob Kerssemakers, 2022
%:JWJK_A---------------------------------------------------

%
%Jacob Kers 2022


clc;
close all;
format short g
%wiel:
wiel.rim=10; %mm
wiel.N_stok=8;  %8
wiel.L_stok=562.5;  %mm, voor symmetrisch 4x
%wiel.L_stok=430;  %mm, voor symmetrisch 4x, kleine doos
wiel.omtrek=wiel.N_stok*wiel.L_stok;
wiel.R0=wiel.omtrek/2/pi;
wiel.diameter=2*wiel.R0;
%doek:
doek.skips=1;
doek.tussenruimte=20; %doek-doek verticaal
doek.zijruimte=135;    %kleinste afstand doek tot lijst
doek.zoom_buisjes=50;
doek.zoom_bovenonder=15;
doek.kg_per_meter=1.7;  %om het strak te trekken (ca. 500 g doek)

%metselkoord:
metselkoord.lus_eenvinger=70;
metselkoord.lus_tweevingers=110;
metselkoord.stopknoop=20;  %plus vrij eindje
metselkoord.omslagverlies_klassiek=25+wiel.rim;  %buitenom

%2 mm zwart spankoord:
koord2mm.lus_eenvinger=70;
koord2mm.lus_tweevingers=140;
koord2mm.paalsteek=140;
koord2mm.stopknoop=20;
koord2mm.centrummarge=150;  %diameter van 'velg'

%spanners:
%spanners.modus='backmount klassiek';
spanners.backmount_L0=400;  %als geen spin
spanners.material='dubbelbungee4mm' ; %'spin';

%spanners.modus='bungee4mm-direct-loop';
spanners.modus='bungee4mm-stopknoop';

spanners.spinhaak=50;
spanners.spin_L0=680-2*spanners.spinhaak;  %vaste lengte onbelast voor een standaard spin
spanners.spin_Ksq=0.55;  %kg per %rek  volgens kg=Ksq*(%rek^0.5) 

spanners.backbungee_L0=680;  %lengte onbelast
spanners.spin_Ksq=0.55;  %kg per %rek  volgens kg=Ksq*(%rek^0.5) 

spanners.bungee_direkt_haak=15;  % mm naar binnen wegens haakje
spanners.bungee_direkt_tiewrap_connect=20;  % verbinding verlies (tiewrap overlap)
spanners.bungee_direkt_stopknoop=20;  %  stopknoop verlies (1 knoop)

spanners.bungee4mm_Ksq=0.45;  %kg per %rek  volgens kg=Ksq*(%rek^0.5) dubbele streng
spanners.bungee6mm_Ksq=0.50;  %kg per %rek  volgens kg=Ksq*(%rek^0.5) dubbele streng
%voorspanners:
voorspanner.modus='centraal';
voorspanner.modus='verticaal';

N_full_blokslots=((wiel.N_stok/4)*2)-1;  %N=mid+top
doek.N_stroken=(N_full_blokslots)*2+1;
anglepersstrook=360/wiel.N_stok/2;
radsperstrook=anglepersstrook*pi/180;

if strcmp(spanners.modus, 'bungee4mm-direct-loop') || ...
   strcmp(spanners.modus, 'bungee4mm-stopknoop')
    wiel.R0_eff=wiel.R0-spanners.bungee_direkt_haak;  %doek correctie
else
    wiel.R0_eff=wiel.R0;
end

hoogte(1)=wiel.R0*sin(radsperstrook/2);
lengte(1)=2*wiel.R0*cos(radsperstrook/2);
for ii=1:N_full_blokslots
    hoogte(ii+1)=wiel.R0_eff*sin(radsperstrook/2+ii*radsperstrook);
    lengte(ii+1)=2*wiel.R0_eff*cos(radsperstrook/2+ii*radsperstrook);
end

stroken_ruimte_H=([fliplr(diff(hoogte)) 2*hoogte(1) diff(hoogte)]');
stroken_gestikt_H=stroken_ruimte_H-doek.tussenruimte;
stroken_te_snijden_H=round(stroken_gestikt_H+2*doek.zoom_bovenonder);
stroken_ruimte_L=([fliplr((lengte))  lengte(2:end)]');
stroken_gestikt_L=stroken_ruimte_L-2*doek.zijruimte;  %vanaf bovenblok
stroken_te_snijden_L=round(stroken_gestikt_L+2*doek.zoom_buisjes);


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
title([spanners.modus, '; ' num2str(wiel.N_stok), ' stokken']);

%% buisjes
a0=0;
for ix=1:wiel.N_stok
    busje.ai(ix)=a0+(ix-1)*radsperstrook*2;
    busje.x(ix)=rr/2+wiel.R0*cos(busje.ai(ix));
    busje.y(ix)=rr/2+wiel.R0*sin(busje.ai(ix));
    plot(busje.x,busje.y, 'ksq', 'MarkerSize', 4, 'MarkerFaceColor', 'y');
end

%% blokjes
a0=radsperstrook/2;
for ix=1:2*wiel.N_stok
    blokjes.ai(ix)=a0+(ix-1)*radsperstrook;
    blokjes.x(ix)=wiel.R0*cos(blokjes.ai(ix));
    blokjes.y(ix)=wiel.R0*sin(blokjes.ai(ix));
    plot(rr/2+blokjes.x,rr/2+blokjes.y, 'ko', 'MarkerSize', 5,'MarkerFaceColor', 'w');
end

%% haakjes (=koordcontact)
haakjes=blokjes; %transfer values
a0=radsperstrook/2;
for ix=1:2*wiel.N_stok
    haakjes.ai(ix)=a0+(ix-1)*radsperstrook;
    haakjes.x(ix)=wiel.R0_eff*cos(haakjes.ai(ix));
    haakjes.y(ix)=wiel.R0_eff*sin(haakjes.ai(ix));
    plot(rr/2+haakjes.x,rr/2+haakjes.y, 'bx', 'MarkerSize', 5,'MarkerFaceColor', 'w');
end

%% voorspanners
koord2mm.werklengte=[];
switch voorspanner.modus
    case 'centraal'
        koord2mm.werkstraal=wiel.R0-koord2mm.centrummarge/2;
        for ix=1:2*wiel.N_stok
            x0=rr/2+haakjes.x(ix);
            y0=rr/2+haakjes.y(ix);
            ai_mid_i=busje.ai(ceil(ix/2))+radsperstrook;
            x1=rr/2+(wiel.R0-koord2mm.werkstraal)*cos(ai_mid_i);
            y1=rr/2+(wiel.R0-koord2mm.werkstraal)*sin(ai_mid_i);    
            koord2mm.werklengte(ix,1)=2*((x1-x0)^2+(y1-y0)^2)^0.5;
            plot([x0 x1],[y0 y1], 'r--', 'LineWidth', 1);
        end
    case 'verticaal'
        LB=length(haakjes.x);
        for ix=1:wiel.N_stok
            x0=rr/2+haakjes.x(ix);
            y0=rr/2+haakjes.y(ix);
            x1=rr/2+haakjes.x(LB-ix+1);
            y1=rr/2+haakjes.y(LB-ix+1);    
            koord2mm.werklengte(ix,1)=2*((x1-x0)^2+(y1-y0)^2)^0.5;
            plot([x0 x1],[y0 y1], 'r--', 'LineWidth', 1);
        end
end
%knoopextra=koord2mm.lus_tweevingers+koord2mm.stopknoop;
knoopextra=koord2mm.paalsteek;
koord2mm.kniplengte=koord2mm.werklengte+2*(knoopextra);

%midstrook:
strook_i=1;
x_R=rr/2+lengte(1)/2-doek.zijruimte;
x_L=rr/2-lengte(1)/2+doek.zijruimte;
y_T=rr/2+hoogte(1)-doek.tussenruimte/2;
y_B=rr/2-hoogte(1)+doek.tussenruimte/2;
plot_rectangle(x_R, x_L, y_T,y_B);
LTRB=[x_L y_T x_R y_B]-rr/2;

bungeelengtes=zeros(doek.N_stroken,1);
koordlengtes=zeros(doek.N_stroken,1);
rekking=zeros(doek.N_stroken,1);
spankracht=zeros(doek.N_stroken,1);
mid_i=round((doek.N_stroken-1)/2)+1;

plot_koord=1;
[L_koord, rek, kg_nodig, L_bungee]=calc_koordlengte(strook_i,LTRB, doek, blokjes, haakjes, metselkoord, spanners, rr,spanners.modus,plot_koord);

bungeelengtes(mid_i)=L_bungee;
koordlengtes(mid_i)=L_koord;
rekking(mid_i)=rek;
spankracht(mid_i)=kg_nodig;

%hoekpunten stroken boven-onder
for strook_i=2:N_full_blokslots+1-doek.skips
    x_R=rr/2+lengte(strook_i)/2-doek.zijruimte;
    x_L=rr/2-lengte(strook_i)/2+doek.zijruimte;
    %boven
    y_T1=rr/2+(hoogte(strook_i)-doek.tussenruimte/2);
    y_B1=rr/2+(hoogte(strook_i-1)+doek.tussenruimte/2);
    %onder
    y_T2=rr/2-(hoogte(strook_i)-doek.tussenruimte/2);
    y_B2=rr/2-(hoogte(strook_i-1)+doek.tussenruimte/2);
     
    if x_R-x_L>0
        plot_koord=1;
        plot_rectangle(x_R, x_L, y_T1,y_B1);
        plot_rectangle(x_R, x_L, y_T2,y_B2);
    else
        plot_koord=0;
    end
    LTRB1=[x_L y_T1 x_R y_B1]-rr/2;
    LTRB2=[x_L y_T2 x_R y_B2]-rr/2;
    %onder:
    [L_koord, rek,kg_nodig,L_bungee]=calc_koordlengte(strook_i,LTRB1, doek, blokjes, haakjes, metselkoord, spanners,rr,spanners.modus,plot_koord);    
    
    bungeelengtes(mid_i+strook_i-1)=L_bungee;
    koordlengtes(mid_i+strook_i-1)=L_koord;
    rekking(mid_i+strook_i-1)=rek;
    spankracht(mid_i+strook_i-1)=kg_nodig;
    %boven:
    [L_koord, rek,kg_nodig]=calc_koordlengte(strook_i,LTRB2, doek, blokjes, haakjes, metselkoord, spanners,rr,spanners.modus,plot_koord);
    bungeelengtes(mid_i-strook_i+1)=L_bungee;
    koordlengtes(mid_i-strook_i+1)=L_koord;
    rekking(mid_i-strook_i+1)=rek;
    spankracht(mid_i-strook_i+1)=kg_nodig;
end

voorspanners=round(koord2mm.kniplengte(1:length(stroken_te_snijden_L)))/10;

if floor(wiel.N_stok/2)~=wiel.N_stok/2  %oneven
    Lcor=2;
else
    Lcor=1;
end

canvas_snijplan_lengte_hoogte_koord_mm_spanners=....
    [stroken_te_snijden_L/10 ...
     stroken_te_snijden_H/10 ...
     round(koordlengtes(Lcor:end))/10 ...
     round(bungeelengtes(Lcor:end))/10 ...
     round(rekking(Lcor:end)) ...
     round(10*spankracht(Lcor:end))/10 ...
     voorspanners];

canvas_snijplan_lengte_hoogte_koord_mm_spanners=canvas_snijplan_lengte_hoogte_koord_mm_spanners(1+doek.skips:end-doek.skips, :);
 
totalen=sum(canvas_snijplan_lengte_hoogte_koord_mm_spanners);

%lijnwerk
disp('wiel');
disp(wiel);
disp('doek');
disp(doek);
disp('koord_wiel');
disp(koord2mm);
disp('koord_doek');
disp(metselkoord);
disp('spanners');
disp(spanners);
disp('canv_knipL_canv_knipH_knipkoord_knipbungee_rek%_kg_knipvoorspanners');
disp(canvas_snijplan_lengte_hoogte_koord_mm_spanners);
disp('totalen')
disp(totalen)

function plot_rectangle(x_R, x_L, y_T, y_B)
Lw=1;
plot([x_L x_L],[y_B y_T], 'k-','LineWidth', Lw);
plot([x_L x_R],[y_T y_T], 'k-','LineWidth', Lw);
plot([x_R x_R],[y_B y_T], 'k-', 'LineWidth', Lw);
plot([x_R x_L],[y_B y_B], 'k-', 'LineWidth', Lw);

function [L_koord, rek, kg_nodig, L_bungee_knip]=calc_koordlengte(ID_plus,LTRB, doek, blokjes, haakjes, metselkoord, spanners, rr, modus,plot_koord);
%nodig: 
%wiel, blokje, hoekpunten, koord_doek, spanners
% blokje.ai(ix)  %hoek blokje 1 en 2 en halfway
%calc:
%punten voor 1 koord:
% 1: top buisje
% 2: top blokje (midpunt)
% 3: spanner punt (bij spin klassiek)
% 4: bot blokje(midpunt)
% 5: bot buisje

if LTRB(2)<0 %mirror bottom
    ID=length(blokjes.ai)-ID_plus+1;
    to_equator=-1;
else
    ID=ID_plus;
    to_equator=+1;
end

koord_x1=LTRB(3);
koord_y1=LTRB(2);
koord_x2=haakjes.x(ID);
koord_y2=haakjes.y(ID);
koord_x5=koord_x1;
koord_y5=LTRB(4);

if ID==1   
 alpha_mid=(blokjes.ai(ID)+(blokjes.ai(end))-2*pi)/2;
    koord_y4=haakjes.y(end);
    koord_x4=haakjes.x(end);
else    
    alpha_mid=(haakjes.ai(ID)+blokjes.ai(ID-to_equator))/2;
    koord_y4=haakjes.y(ID-to_equator);
    koord_x4=haakjes.x(ID-to_equator);;
end
%% reken hier de benodigde spanning uit (per doek)
langste_overbrugging=koord_x4*2;
kg_nodig=doek.kg_per_meter*langste_overbrugging/1000;  %in m

%bereken lengte koorden en elastiek:
switch modus %specifieke gedeelte:
    case 'backmount klassiek'
        
        switch spanners.material
            case 'spin' %spinnen achteraan op metselkoord-lussen
            %vast 2kgcanvas_lengte_hoogte_koord_mm rek% kg voorspanners
            
            rek=(kg_nodig/spanners.spin_Ksq).^2; %in rek percentage
            L_bungee_knip=spanners.spin_L0; %elastisch gedeelte vaste lengte...
            L_bungee_extra=2*spanners.spinhaak;  %niet-rekkend gedeelte
            oprek=(1/(1+rek/100));
            L_eff=oprek*L_bungee_knip+L_bungee_extra;
                       
            case 'dubbelbungee4mm'
            rek=(kg_nodig/spanners.bungee4mm_Ksq).^2; %in rek percentage
            L_bungee_knip=spanners.backmount_L0; %vaste kniplengte...
            L_bungee_extra=-2*spanners.bungee_direkt_stopknoop;
            oprek=(1/(1+rek/100));
            L_eff=oprek*L_bungee_knip;  %don't count the knots
        end
        
        %xy-3 is positie achter-spinhaken:
        koord_x3=((L_eff/2))*cos(alpha_mid);
        koord_y3=(koord_y5+koord_y1)/2;
        dist01=abs(koord_y5-koord_y1);
        dist12=((koord_x2-koord_x1)^2+(koord_y2-koord_y1)^2)^0.5;
        dist23=((koord_x3-koord_x2)^2+(koord_y3-koord_y2)^2)^0.5;
        dist34=((koord_x4-koord_x3)^2+(koord_y4-koord_y3)^2)^0.5;
        dist45=((koord_x5-koord_x4)^2+(koord_y5-koord_y4)^2)^0.5;
        LR=[-1 1];  %boven en onder
        for lri=1:2
            if plot_koord
                plot(rr/2+LR(lri)*[koord_x1 koord_x2], rr/2+[koord_y1 koord_y2],'b-');
                plot(rr/2+LR(lri)*[koord_x4 koord_x5], rr/2+[koord_y4 koord_y5],'b-');
                plot(rr/2+LR(lri)*[koord_x2 koord_x3], rr/2+[koord_y2 koord_y3],'b-');
                plot(rr/2+LR(lri)*[koord_x3 koord_x4], rr/2+[koord_y3 koord_y4],'b-');
            end
        end
        L_koord=dist01+ dist12+dist23+dist34+dist45+...
                metselkoord.omslagverlies_klassiek+ ...
                metselkoord.stopknoop;
        
     case 'bungee4mm-direct-loop'
        %bungee koord loopt als doorlopende lus voor de lijst door haakjes.
        %met twee stopknoopjes vast.
        %haakjes:
        alphaT=haakjes.ai(ID);
        if ID==1   
            alphaB=haakjes.ai(end)-2*pi;           
        else    
            alphaB=haakjes.ai(ID-to_equator);
        end
        %haakjes:
        koord_x2h=koord_x2-abs(spanners.bungee_direkt_haak*cos(alphaT));
        koord_y2h=koord_y2-to_equator*abs(spanners.bungee_direkt_haak*sin(alphaT));
        koord_x4h=koord_x4-abs(spanners.bungee_direkt_haak*cos(alphaB));
        koord_y4h=koord_y4-to_equator*abs(spanners.bungee_direkt_haak*sin(alphaB));
        
        
         dist01=abs(koord_y5-koord_y1);
         dist12h=((koord_x2h-koord_x1)^2+(koord_y2h-koord_y1)^2)^0.5;
         dist2h4h=((koord_x4h-koord_x2h)^2+(koord_y4h-koord_y2h)^2)^0.5;
         dist4h5=((koord_x5-koord_x4h)^2+(koord_y5-koord_y4h)^2)^0.5;
%         
        
        LR=[-1 1];  %boven en onder
        for lri=1:2
            if plot_koord
                plot(rr/2+LR(lri)*[koord_x1 koord_x2h], rr/2+[koord_y1 koord_y2h],'b-');
                plot(rr/2+LR(lri)*[koord_x2h koord_x4h], rr/2+[koord_y2h koord_y4h],'b-');
                plot(rr/2+LR(lri)*[koord_x5 koord_x4h], rr/2+[koord_y5 koord_y4h],'b-');
            end
        end
     
        %kg per %rek  volgens kg=Ksq*(%rek^0.5) dubbele streng
        %--> rek = [kg/Ksq]^2; 
        rek=(kg_nodig/spanners.bungee4mm_Ksq).^2; %in rek percentage
        oprek=(1/(1+rek/100));
        L_koord=oprek*(dist01+ dist12h+dist2h4h+dist4h5)+...
                  2*spanners.bungee_direkt_stopknoop;  % mm naar binnen
        L_bungee_knip=L_koord;
        
    
    
    
    case 'bungee4mm-stopknoop'
        %bungee koord loopt door de dubbele lijst heen en eindigt op
        %stopknoop
        %haakjes
        %blokjes zijn hier gewoon de lijst-passeer punten
        alphaT=blokjes.ai(ID);
        if ID==1   
            alphaB=blokjes.ai(end)-2*pi;           
        else    
            alphaB=blokjes.ai(ID-to_equator);
        end
        %haakjes:
        koord_x2h=koord_x2;
        koord_y2h=koord_y2;
        koord_x4h=koord_x4;
        koord_y4h=koord_y4;
        
         
         dist01=abs(koord_y5-koord_y1);  %in buisje
         dist12h=((koord_x2h-koord_x1)^2+(koord_y2h-koord_y1)^2)^0.5;  %top buisje naar lijst
         dist4h5=((koord_x5-koord_x4h)^2+(koord_y5-koord_y4h)^2)^0.5; % bot buisje naar lijst
%         
        
        LR=[-1 1];  %boven en onder
        for lri=1:2
            if plot_koord
                plot(rr/2+LR(lri)*[koord_x1 koord_x2h], rr/2+[koord_y1 koord_y2h],'b-');
                plot(rr/2+LR(lri)*[koord_x5 koord_x4h], rr/2+[koord_y5 koord_y4h],'b-');
            end
        end
        %reken hier de benodigde spanning uit (per doek), daarna de rek
        langste_overbrugging=koord_x4*2;
        kg_nodig=doek.kg_per_meter*langste_overbrugging/1000;  %in m
        %kg per %rek  volgens kg=Ksq*(%rek^0.5) dubbele streng
        %--> rek = [kg/Ksq]^2; 
        rek=(kg_nodig/spanners.bungee4mm_Ksq).^2; %in rek percentage
        oprek=(1/(1+rek/100));
         L_koord=oprek*(dist01+ dist12h+dist4h5)+...
                  2*spanners.bungee_direkt_stopknoop;  
        L_bungee_knip=L_koord;
end

