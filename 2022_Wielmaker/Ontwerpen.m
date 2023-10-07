[wiel, doek, koord, elastix]=get_primary_design(design);
switch design
    case 'Arikok'
        %% wiel: hoofdas
        wiel.rim=10; %mm, tenstokdikte, alleen gebruikt voor plotten
        wiel.N_stok=9;  %8
        wiel.L_stok=500;  %mm, voor symmetrisch 4x
        wiel.binnenmarge=15;  % mm naar binnen vanaf hoofdas, bv. wegens haakje of andersoortig
        wiel.zijruimte=135;    %kleinste afstand doek tot lijst

        %% doek: maten en eigenschappen
        doek.skips=1;  % skip top en bottom N stroken
        doek.tussenruimte=30; %doek-doek verticaal
        doek.zoom_buisjes=50;
        doek.zoom_bovenonder=20;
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
        switch 1
            case 1
                koord.voorspanners.stijl='verticaal'; 
            case 2    
                koord.voorspanners.stijl='centraal'; % als een fietswiel
                koord.voorspanners.centrummarge=150; % diameter van 'velg' (als centraal)
        end

        %% spanners:  hoe en waarmee het doek wordt aangespannnen:
        %kan een combinatie zijn van koord.metsel en spin of bungee
        %elastix.modus='backmount klassiek';
        elastix.backmount_L0=400;  %als geen spin, vaste afstand voor bungee
        elastix.material='dubbelbungee4mm' ; %'spin';

        %elastix.stijl='bungee4mm-direct-loop';
        elastix.stijl='bungee4mm-stopknoop';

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
end

