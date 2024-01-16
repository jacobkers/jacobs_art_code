function [L_koord, rek, kg_nodig, L_bungee_knip]=calc_and_plot_koordlengte(ID_plus,LTRB, wiel, doek, koord, blokjes, haakpunten,  image_size,plot_it)
%Reken eerst geometrie uit
%calc:
%punten voor 1 koord: rechterzijde aanzicht, klok mee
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
koord_x2=haakpunten.x(ID);
koord_y2=haakpunten.y(ID);
koord_x5=koord_x1;
koord_y5=LTRB(4);

if ID==1   
 alpha_mid=(haakpunten.ai(ID)+(blokjes.ai(end))-2*pi)/2;
    koord_y4=haakpunten.y(end);
    koord_x4=haakpunten.x(end);
else    
    alpha_mid=(haakpunten.ai(ID)+blokjes.ai(ID-to_equator))/2;
    koord_y4=haakpunten.y(ID-to_equator);
    koord_x4=haakpunten.x(ID-to_equator);;
end
%% reken hier de benodigde spanning uit (per doek)
langste_overbrugging=koord_x4*2;
doekhoogte_correctie=abs(koord_y5-koord_y1)/300;  %smaller doek is minder spankracht
dubbeldoek_correctie=1.0*strcmp(doek.zijzoomstijl, 'omzoom') + ...
                     1.5*strcmp(doek.zijzoomstijl, 'doorloop');
kg_nodig=doek.kg_per_meter * ...
          langste_overbrugging * ...
          doekhoogte_correctie/1000 * ... %in m
          dubbeldoek_correctie;
         

%bereken lengte koorden en elastiek: verschillende ontwerpen
switch koord.doekspanners.stijl %specifieke gedeelte:
    case 'backmount klassiek'       
        switch koord.doekspanners.material
            case 'spin' %spinnen achteraan op koord.metsel-lussen
            %vast 2kgcanvas_lengte_hoogte_koord_mm rek% kg voorspanners           
            rek=(kg_nodig/koord.doekspanners.Ksq).^2; %in rek percentage
            L_bungee_knip=koord.doekspanners.L0; %elastisch gedeelte vaste lengte...
            L_bungee_extra=2*elastix.spin_haak;  %niet-rekkend gedeelte
            oprek=(1/(1+rek/100));
            L_eff=oprek*L_bungee_knip+L_bungee_extra;                       
            case 'bungee4mm' %duplex, dus twee strengen per buis  
            rek=(kg_nodig/koord.doekspanners.Ksq).^2; %in rek percentage
            L_bungee_knip=koord.doekspanners.backmount_L0; %vaste kniplengte...
            L_bungee_extra=-2*koord.doekspanners.bungee_direkt_stopknoop;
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
        if plot_it
            for lri=1:2      
                    plot(image_size/2+LR(lri)*[koord_x1 koord_x2], image_size/2+[koord_y1 koord_y2],'b-');
                    plot(image_size/2+LR(lri)*[koord_x4 koord_x5], image_size/2+[koord_y4 koord_y5],'b-');
                    plot(image_size/2+LR(lri)*[koord_x2 koord_x3], image_size/2+[koord_y2 koord_y3],'b-');
                    plot(image_size/2+LR(lri)*[koord_x3 koord_x4], image_size/2+[koord_y3 koord_y4],'b-');
            end
        end
        L_koord=dist01+ dist12+dist23+dist34+dist45+...
                koord.metsel.omslagverlies_klassiek+ ...
                koord.metsel.stopknoop;       
     case 'bungee_loop'
        %bungee koord loopt als doorlopende lus voor de lijst door haakpunten.
        %met twee tiewraps vast.
        %haakpunten:
        alphaT=haakpunten.ai(ID);
        if ID==1   
            alphaB=haakpunten.ai(end)-2*pi;           
        else    
            alphaB=haakpunten.ai(ID-to_equator);
        end
        %haakpunten:
        koord_x2h=koord_x2-abs(wiel.binnenmarge*cos(alphaT));
        koord_y2h=koord_y2-to_equator*abs(wiel.binnenmarge*sin(alphaT));
        koord_x4h=koord_x4-abs(wiel.binnenmarge*cos(alphaB));
        koord_y4h=koord_y4-to_equator*abs(wiel.binnenmarge*sin(alphaB));
        dist01=abs(koord_y5-koord_y1);      %buis-buis
        dist12h=((koord_x2h-koord_x1)^2+(koord_y2h-koord_y1)^2)^0.5; %top buis-blok
        dist2h4h=((koord_x4h-koord_x2h)^2+(koord_y4h-koord_y2h)^2)^0.5; %blok-blok
        dist4h5=((koord_x5-koord_x4h)^2+(koord_y5-koord_y4h)^2)^0.5; %bot blok-buis
        LR=[-1 1];  %boven en onder
        if plot_it
            for lri=1:2
                    plot(image_size/2+LR(lri)*[koord_x1 koord_x2h], image_size/2+[koord_y1 koord_y2h],'b-');
                    plot(image_size/2+LR(lri)*[koord_x2h koord_x4h], image_size/2+[koord_y2h koord_y4h],'b-');
                    plot(image_size/2+LR(lri)*[koord_x5 koord_x4h], image_size/2+[koord_y5 koord_y4h],'b-');
            end     
        end
        %kg per %rek  volgens kg=Ksq*(%rek^0.5) dubbele streng
        %--> rek = [kg/Ksq]^2; 
        rek=(kg_nodig/koord.doekspanners.Ksq).^2; %in rek percentage
        oprek=(1/(1+rek/100));
        L_koord=oprek*(dist01+ dist12h+dist2h4h+dist4h5)+...
                  2*koord.doekspanners.stopknoop;  % mm naar binnen
        L_bungee_knip=L_koord; 
    case 'bungee_loop_dubbel'
        %bungee koord loopt als doorlopende lus door de buisjes, dus vier
        %strengen per buisje trekken--> 2x stijver
        %met twee tiewraps vast.
        %haakpunten:
        alphaT=haakpunten.ai(ID);
        if ID==1   
            alphaB=haakpunten.ai(end)-2*pi;           
        else    
            alphaB=haakpunten.ai(ID-to_equator);
        end
        %haakpunten:
        koord_x2h=koord_x2-abs(wiel.binnenmarge*cos(alphaT));
        koord_y2h=koord_y2-to_equator*abs(wiel.binnenmarge*sin(alphaT));
        koord_x4h=koord_x4-abs(wiel.binnenmarge*cos(alphaB));
        koord_y4h=koord_y4-to_equator*abs(wiel.binnenmarge*sin(alphaB));
        dist01=abs(koord_y5-koord_y1);  %buis-buis
        dist12h=((koord_x2h-koord_x1)^2+(koord_y2h-koord_y1)^2)^0.5; %top buis-blok
        dist4h5=((koord_x5-koord_x4h)^2+(koord_y5-koord_y4h)^2)^0.5; %bot blok-buis
        LR=[-1 1];  %boven en onder
        if plot_it
            for lri=1:2
                    plot(image_size/2+LR(lri)*[koord_x1 koord_x2h], image_size/2+[koord_y1 koord_y2h],'b-', 'LineWidth', 2);
                    plot(image_size/2+LR(lri)*[koord_x5 koord_x4h], image_size/2+[koord_y5 koord_y4h],'b-', 'LineWidth', 2);
            end 
        end
        %kg per %rek  volgens kg=Ksq*(%rek^0.5) dubbele streng
        %--> rek = [kg/Ksq]^2; 
        rek=((kg_nodig)/(2*koord.doekspanners.Ksq)).^2; %in rek percentage, let op: dubbel duplex stijfheid
        oprek=(1/(1+rek/100));
        L_koord=2*(oprek*(dist01+ dist12h+dist4h5))+...
                  koord.doekspanners.tiewrap_connect; 
        L_bungee_knip=L_koord;       
    case 'bungee_hiddenloop'
        %alls dubbeloop, maar bungee koord zit als verstopte lus tussen
        %twee lussen metselkoord. standaardlengte bungee is 20 knip, 18
        %ongerekt, 9cm als lus in buisje. De brekening gaat alleen over het metselkoord
        
        %haakpunten:
        alphaT=haakpunten.ai(ID);
        if ID==1   
            alphaB=haakpunten.ai(end)-2*pi;           
        else    
            alphaB=haakpunten.ai(ID-to_equator);
        end
        %haakpunten:
        koord_x2h=koord_x2-abs(wiel.binnenmarge*cos(alphaT));
        koord_y2h=koord_y2-to_equator*abs(wiel.binnenmarge*sin(alphaT));
        koord_x4h=koord_x4-abs(wiel.binnenmarge*cos(alphaB));
        koord_y4h=koord_y4-to_equator*abs(wiel.binnenmarge*sin(alphaB));
        dist01=abs(koord_y5-koord_y1);  %buis-buis
        dist12h=((koord_x2h-koord_x1)^2+(koord_y2h-koord_y1)^2)^0.5; %top buis-blok
        dist4h5=((koord_x5-koord_x4h)^2+(koord_y5-koord_y4h)^2)^0.5; %bot blok-buis
        LR=[-1 1];  %boven en onder
        if plot_it
            for lri=1:2
                    plot(image_size/2+LR(lri)*[koord_x1 koord_x2h], image_size/2+[koord_y1 koord_y2h],'b--', 'LineWidth', 1);
                    plot(image_size/2+LR(lri)*[koord_x5 koord_x4h], image_size/2+[koord_y5 koord_y4h],'b--', 'LineWidth', 1);
            end 
        end
        %kg per %rek  volgens kg=Ksq*(%rek^0.5) dubbele streng
        %--> rek = [kg/Ksq]^2; 
        L_bungee_knip=200;
        rek=((kg_nodig)/(2*koord.doekspanners.Ksq)).^2; %in rek percentage, let op: dubbel duplex stijfheid
        oprek=(1/(1+rek/100));
        %we rekenen het uit per buiten-lus
        hidden_L=oprek*180/2; %helft van binnen
        
        
        L_koord1=2*(dist01/2+ dist12h)+50; %top, in mm
        L_koord2=2*(dist01/2+ dist4h5)+50; %bot, in mm
        L_koord=L_koord1;  %voor later 1-col
        L_bungee_knip=L_koord2;
            
    case 'bungee_stopknoop'
        %bungee koord eindigt met stopknoopje op haakjes
        alphaT=blokjes.ai(ID);
        if ID==1   
            alphaB=blokjes.ai(end)-2*pi;           
        else    
            alphaB=blokjes.ai(ID-to_equator);
        end
        %haakpunten:
        koord_x2h=koord_x2;
        koord_y2h=koord_y2;
        koord_x4h=koord_x4;
        koord_y4h=koord_y4;
        dist01=abs(koord_y5-koord_y1);  %in buisje
        dist12h=((koord_x2h-koord_x1)^2+(koord_y2h-koord_y1)^2)^0.5;  %top buisje naar lijst
        dist4h5=((koord_x5-koord_x4h)^2+(koord_y5-koord_y4h)^2)^0.5; % bot buisje naar lijst
        LR=[-1 1];  %boven en onder
        if plot_it
            for lri=1:2
                    plot(image_size/2+LR(lri)*[koord_x1 koord_x2h], image_size/2+[koord_y1 koord_y2h],'b-');
                    plot(image_size/2+LR(lri)*[koord_x5 koord_x4h], image_size/2+[koord_y5 koord_y4h],'b-');
            end
        end
        %reken hier de benodigde spanning uit (per doek), daarna de rek
        langste_overbrugging=koord_x4*2;
        kg_nodig=doek.kg_per_meter*langste_overbrugging/1000;  %in m
        %kg per %rek  volgens kg=Ksq*(%rek^0.5) dubbele streng
        %--> rek = [kg/Ksq]^2; 
        rek=(kg_nodig/koord.doekspanners.Ksq).^2; %in rek percentage
        oprek=(1/(1+rek/100));
         L_koord=oprek*(dist01+ dist12h+dist4h5)+...
                  2*koord.doekspanners.stopknoop;  
        L_bungee_knip=L_koord;
    case 'metselkoord_dubbellus'
        %gewoon dubbele lus door buis met extra knoopruimte, eindigt op haakje of
        %bolletje
        alphaT=blokjes.ai(ID);
        if ID==1   
            alphaB=blokjes.ai(end)-2*pi;           
        else    
            alphaB=blokjes.ai(ID-to_equator);
        end
        %haakpunten:
        koord_x2h=koord_x2;
        koord_y2h=koord_y2;
        koord_x4h=koord_x4;
        koord_y4h=koord_y4;
        dist01=abs(koord_y5-koord_y1);  %in buisje
        dist12h=((koord_x2h-koord_x1)^2+(koord_y2h-koord_y1)^2)^0.5;  %top buisje naar lijst
        dist4h5=((koord_x5-koord_x4h)^2+(koord_y5-koord_y4h)^2)^0.5; % bot buisje naar lijst
        LR=[-1 1];  %boven en onder
        if plot_it
            for lri=1:2
                    plot(image_size/2+LR(lri)*[koord_x1 koord_x2h], image_size/2+[koord_y1 koord_y2h],'b-');
                    plot(image_size/2+LR(lri)*[koord_x5 koord_x4h], image_size/2+[koord_y5 koord_y4h],'b-');
            end
        end
        rek=0;
        L_koord=2*(dist01+ dist12h+dist4h5)+...
                  2*koord.doekspanners.stopknoop+koord.doekspanners.sliplusextra;  
        L_bungee_knip=L_koord;
end
