function [wiel, doek, koord, materialen,extern]=Ontwerpen(design);

%defaults (als basis Arikok/Curacao) 
cur_code_pth=pwd; cd .. ; main_code_path=pwd; addpath([main_code_path '\tools']);
cd(cur_code_pth); addpath(genpath(pwd));

[wiel, doek, koord, materialen,extern]=get_defaults;

%overrides per ontwerp:
switch design
     case 'Arikok'
        %alles als default, gebaseerd op 9 paar 50cm tenstokken decathlon, 
        % houtblokjes en tiewraps, 'Arikok' en 'Curacao' identiek. 
        %Maten werken ook met 6-segmenten lijst, dan 3 blokjes per eenheid 
        % gemaakt: 
        % 2023_02_24 CUR Rondje Pontje
        % 2023_02_16 Rondje Arikok
    case 'Arikok_var'  %probeer wat varianten
        koord.doekspanners.stijl= 'bungee_loop_dubbel';
    case 'Cyclomania' 
        %gebruikte inferieure 60 cm tentstokken...       
        wiel.N_stok=8;  %8
        wiel.L_stok=600;  %mm, 
        wiel.binnenmarge=15;  % mm naar binnen vanaf hoofdas, bv. wegens haakje of andersoortig
        wiel.zijruimte=50;    %kleinste afstand doek tot lijst 
        %2022_08_11 Cyclomania 2
    case 'Skuytevaert' 
        %gebruikt met vier-segments houtlijst; volgende keer binenmarge
        %kleiner voor weidsheid. Zoom wat klein, past (en beter) in de 9-stoks lijst
        wiel.N_stok=8;  %8
        wiel.L_stok=565;  %mm, voor symmetrisch 4x
        wiel.binnenmarge=15;  % mm naar binnen vanaf hoofdas, bv. wegens haakje of andersoortig
        wiel.zijruimte=150;    %kleinste afstand doek tot lijst
        %gemaakt:
        % 2023_07_04 Rond Skuytevaert
        % 2023_04_30 Racing Days
    case 'Alu4M'  %
        %gebaseerd op standaard 1m/2m aluminium buis, buiten 10mm, binnen 8      
        wiel.N_stok=8;  
        wiel.L_stok=500;  
        wiel.binnenmarge=15;  
        wiel.zijruimte=50;    
        doek.tussenruimte=30;
        koord.doekspanners.stijl= 'bungee_hiddenloop';
    case 'Synthetic Cell'  %
        %gebaseerd op standaard 1m/2m aluminium buis, buiten 10mm, binnen 8      
        wiel.N_stok=8;  
        wiel.L_stok=500;  
        wiel.binnenmarge=15;  
        wiel.zijruimte=50;    
        doek.tussenruimte=40;
        extern.stroken_image='Peer Review.jpg';
        extern.cropit=0.07;
        extern.crop_x=-0.001;
        extern.crop_y=-0.02;
      case 'Alu6M'  %
        %gebaseerd op standaard 1m/2m aluminium buis, buiten 10mm, binnen 8      
        wiel.N_stok=12;
        wiel.L_stok=500;
        wiel.binnenmarge=15;
        wiel.zijruimte=75;
        doek.tussenruimte=40;
        doek.zoom_buisjes=20;
    case 'CarlDenig_pilot'  %
        %Gebruikt de witte driehoeksprofiel-lijst (6 segmenten) 
        %buitenrand is 75 cm per segment, de 'haakjes' zijn hier houten bolletjes
        %en steken 60 mm naar binnen. Gebruikt geen bungeekoord maar
        %scheerlijnen
        wiel.N_stok=9;  
        wiel.L_stok=500;  
        wiel.binnenmarge=60;  
        wiel.zijruimte=85;    
        doek.tussenruimte=30;
        koord.doekspanners.stijl='metselkoord_dubbellus';
     case 'CarlDenig_doorloop'  %
        %Gebruikt de witte driehoeksprofiel-lijst (6 segmenten) 
        %buitenrand is 75 cm per segment, de 'haakjes' zijn hier houten bolletjes
        %en steken 60 mm naar binnen. Gebruikt geen bungeekoord maar
        %scheerlijnen
        wiel.N_stok=8;  
        wiel.L_stok=500;  
        wiel.binnenmarge=10;  
        wiel.zijruimte=80;    
        doek.tussenruimte=40;  
        doek.zoom_buisjes=20;
        doek.zijzoomstijl='doorloop';
        koord.doekspanners.stijl= 'bungee_loop_dubbel';
    case 'Jupiter'        
        wiel.N_stok=12;  
        wiel.L_stok=500; 
        wiel.binnenmarge=15;
        wiel.zijruimte=100;
        extern.stroken_image='zonnebloem3.jpg';
        extern.cropit=0.1;
        extern.crop_x=-0.01;
        extern.crop_y=-0.01;
    case 'Dag en nacht_doorloop'
        %alles als boven maar doek loopt door, omslag buisjes fungeert als
        %stikzoom achterop (of ergens anders)
        wiel.N_stok=8;  
        wiel.L_stok=500;  
        koord.doekspanners.stijl= 'bungee_loop_dubbel';
        doek.zijzoomstijl='doorloop';  %'doorloop';
        doek.zoom_buisjes=20; 
        wiel.zijruimte=50;
        extern.stroken_image='zonnebloem3.jpg';  %3:0.15/-0.01/-0.01
        extern.cropit=0.18;
        extern.crop_x=-0.01;
        extern.crop_y=-0.01;
end

%% afgeleiden: haakpunten, blokjes
wiel.omtrek=wiel.N_stok*wiel.L_stok;
wiel.R0=wiel.omtrek/2/pi;
wiel.R0_aanhaak=wiel.R0-wiel.binnenmarge;  %correctie naar binnenste ring
wiel.diameter=2*wiel.R0;
N_full_blokslots=((wiel.N_stok/4)*2)-1;  %N=mid+top
doek.N_stroken=(N_full_blokslots)*2+1;

%% voeg specifieke materiaal- en type eigenschappen toe
switch koord.voorspanners.materiaal
    case 'metselkoord', koord.voorspanners=add_fields(koord.voorspanners, materialen.metselkoord);
    case 'zwart2mm', koord.voorspanners=add_fields(koord.voorspanners, materialen.zwart2mm);    
end

switch koord.doekspanners.stijl
    case 'bungee_loop', koord.doekspanners=add_fields(koord.doekspanners, materialen.bungee4mm); 
    case 'bungee_loop_dubbel', koord.doekspanners=add_fields(koord.doekspanners, materialen.bungee4mm);
    case 'bungee_stopknoop', koord.doekspanners=add_fields(koord.doekspanners, materialen.bungee4mm);
    case 'bungee_hiddenloop', koord.doekspanners=add_fields(koord.doekspanners, materialen.bungee4mm);
    case 'metselkoord_dubbellus', koord.doekspanners=add_fields(koord.doekspanners, materialen.metselkoord);
    case 'spin', koord.doekspanners=add_fields(koord.doekspanners, materialen.spin);    
end

function [wiel, doek, koord, materialen,extern]=get_defaults
    %% wiel: hoofdas
    wiel.rim=10; %tenstokdikte, alleen gebruikt voor plotten (mm)
    wiel.N_stok=9;  %aantal basis-eenheden
    wiel.L_stok=500;  %voor symmetrisch 4x (mm)
    wiel.binnenmarge=15;  %naar binnen vanaf hoofdas, bv. wegens haakje of andersoortig (mm)
    wiel.zijruimte=135;    %kleinste afstand doek tot lijst (mm)
    wiel.dikte=50;          %voor later, lijstdikte of blokjeshoogte (mm)

    %% doek: maten en eigenschappen
    doek.skips=1;  % skip top en bottom N stroken
    doek.tussenruimte=30; %doek-doek verticaal (mm)
    doek.zoom_buisjes=50; %omzoom voor buisopeningen (mm)
    doek.zijzoomstijl='omzoom';  %'doorloop';
    doek.zoom_bovenonder=15; %omzoom boven en onder (mm)
    doek.kg_per_meter=1.7;  % om 100x30cm (ca.500gram doek) mooi strak te trekken  (kg)

    
    %% lijnen, geometrie
    %voorspanners voor het wiel:
    koord.voorspanners.materiaal='metselkoord';
    koord.voorspanners.skips=2; %centraal(als fietswiel)
    koord.voorspanners.stijl='verticaal'; %centraal(als fietswiel)
    if strcmp(koord.voorspanners.stijl, 'centraal')
        koord.voorspanners.centrummarge=150; % diameter van 'velg' (als centraal)
    end
    %hoe en waarmee het doek wordt aangespannnen:
    koord.doekspanners.backmount_L0=400;  %als geen spin, vaste afstand voor bungee
    koord.doekspanners.materiaal='bungee4mm' ; %'spin';
    koord.doekspanners.stijl= 'bungee_loop'; 
                    %'bungee_loop_dubbel'
                    %'bungee4mm-stopknoop'; 
                    %'bungee4mm-direct-loop'; '
                    % backmount klassiek';
    
    %% materialen
    % metselkoord:
    materialen.metselkoord.lus_eenvinger=70;
    materialen.metselkoord.lus_tweevingers=110; 
        %voor bv. 13 mm houtbolletje!
    materialen.metselkoord.paalsteek=110;
    materialen.metselkoord.stopknoop=20;  %plus vrij eindje
    materialen.metselkoord.scheerlijn=100;  %voor lus van zelfde lengte
    materialen.metselkoord.sliplusextra=200;
    %%2 mm zwart spankoord:
    materialen.zwart2mm.lus_eenvinger=70;
    materialen.zwart2mm.lus_tweevingers=140;
    materialen.zwart2mm.paalsteek=140;
    materialen.zwart2mm.stopknoop=20;    
    %%bungee 4 mm
    materialen.bungee4mm.Ksq=0.45;
    materialen.bungee4mm.tiewrap_connect=20;  % verbinding verlies (tiewrap overlap)
    materialen.bungee4mm.stopknoop=20;  %  stopknoop verlies (1 knoop)
    %%bungee 6 mm:
    materialen.bungee6.bungee6mm.Ksq=0.50;
    materialen.bungee6mm.tiewrap_connect=20;  % verbinding verlies (tiewrap overlap)
    materialen.bungee6mm.stopknoop=25;  %  stopknoop verlies (1 knoop)
    % spin
    materialen.spin.haak=50;
    materialen.spin.L0=680-2*materialen.spin.haak;  %vaste lengte onbelast voor een standaard spin
    materialen.spin.Ksq=0.55;  %kg per %rek  volgens kg=Ksq*(%rek^0.5) 
    materialen.spin.backbungee_L0=680;  %als dubbel bungee, lengte onbelast
 
    %extern
    extern.outpath=swap_path('Dropbox\JK_Art_recent\Continuous\matlab_art_output\2023_Wielmaker\');
    extern.stroken_image='palet.jpg';
    extern.cropit=0.001; 
    extern.crop_x=0;
    extern.crop_y=0;
    