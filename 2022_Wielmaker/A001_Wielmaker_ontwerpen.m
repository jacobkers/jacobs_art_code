function [wiel, doek, koord, elastix]=Ontwerpen(design);

%defaults (als basis Arikok/Curacao) 
%defaults 
[wiel, doek, koord, elastix]=get_defaults;

%overrides per ontwerp:
switch design
    case 'Arikok'
        %alles als boven 
    case 'Skuytevaert'        
        wiel.N_stok=8;  %8
        wiel.L_stok=565;  %mm, voor symmetrisch 4x
        wiel.binnenmarge=15;  % mm naar binnen vanaf hoofdas, bv. wegens haakje of andersoortig
        wiel.zijruimte=150;    %kleinste afstand doek tot lijst      
    case 'Jupiter'        
        wiel.N_stok=12;  %8
        wiel.L_stok=400;  %mm, voor symmetrisch 4x
        wiel.binnenmarge=15;  % mm naar binnen vanaf hoofdas, bv. wegens haakje of andersoortig
        wiel.zijruimte=100;    %kleinste afstand doek tot lijst       
end

%% afgeleiden: haakpunten, blokjes
wiel.omtrek=wiel.N_stok*wiel.L_stok;
wiel.R0=wiel.omtrek/2/pi;
wiel.R0_aanhaak=wiel.R0-wiel.binnenmarge;  %correctie naar binnenste ring
wiel.diameter=2*wiel.R0;
N_full_blokslots=((wiel.N_stok/4)*2)-1;  %N=mid+top
doek.N_stroken=(N_full_blokslots)*2+1;


function [wiel, doek, koord, elastix]=get_defaults
    %% wiel: hoofdas
    wiel.rim=10; %mm, tenstokdikte, alleen gebruikt voor plotten
    wiel.N_stok=9;  
    wiel.L_stok=500;  %mm, voor symmetrisch 4x
    wiel.binnenmarge=15;  % mm naar binnen vanaf hoofdas, bv. wegens haakje of andersoortig
    wiel.zijruimte=135;    %kleinste afstand doek tot lijst

    %% doek: maten en eigenschappen
    doek.skips=1;  % skip top en bottom N stroken
    doek.tussenruimte=30; %doek-doek verticaal
    doek.zoom_buisjes=50;
    doek.zoom_bovenonder=15;
    doek.kg_per_meter=1.7;  %om het mooi strak te trekken (ca. 500 g doek)

    %% tuigage: doek en want
    % metselkoord:
    koord.metsel.lus_eenvinger=70;
    koord.metsel.lus_tweevingers=110;
    koord.metsel.stopknoop=20;  %plus vrij eindje

    %%2 mm zwart spankoord:
    koord.zwart2mm.lus_eenvinger=70;
    koord.zwart2mm.lus_tweevingers=140;
    koord.zwart2mm.paalsteek=140;
    koord.zwart2mm.stopknoop=20;
    %voorspanners:
    koord.voorspanners.skips=2; %centraal(als fietswiel)
    koord.voorspanners.stijl='verticaal'; %centraal(als fietswiel)
    koord.voorspanners.centrummarge=150; % diameter van 'velg' (als centraal)

    %% spanners:  hoe en waarmee het doek wordt aangespannnen:
    %kan een combinatie zijn van koord.metsel en spin of bungee
    %elastix.stijl=
    elastix.backmount_L0=400;  %als geen spin, vaste afstand voor bungee
    elastix.material='dubbelbungee4mm' ; %'spin';
    elastix.stijl= 'bungee4mm-direct-loop'; 
                    %'bungee4mm-stopknoop'; 
                    %'bungee4mm-direct-loop'; '
                    % backmount klassiek';
    % voor als de spanner achteraan zit:
    elastix.spin_haak=50;
    elastix.spin_L0=680-2*elastix.spin_haak;  %vaste lengte onbelast voor een standaard spin
    elastix.spin_Ksq=0.55;  %kg per %rek  volgens kg=Ksq*(%rek^0.5) 
    elastix.backbungee_L0=680;  %lengte onbelast
    elastix.spin_Ksq=0.55;  %kg per %rek  volgens kg=Ksq*(%rek^0.5) 
    elastix.bungee_direkt_tiewrap_connect=20;  % verbinding verlies (tiewrap overlap)
    elastix.bungee_direkt_stopknoop=20;  %  stopknoop verlies (1 knoop)
    elastix.bungee4mm_Ksq=0.45;  %kg per %rek  volgens kg=Ksq*(%rek^0.5) dubbele streng
    elastix.bungee6mm_Ksq=0.50;  %kg per %rek  volgens kg=Ksq*(%rek^0.5) dubbele streng