function A010_Wielmaker_bereken_maten(ontwerp);
%JWJK_A:---------------------------------------------------
% ### Wielmaker
% description: functie om cirkel-lijst uit te rekenen
%    
% approach: gewoon geometrie plus wat rek-eigenschappen.    
%
% references: Jacob Kerssemakers, 2022
%:JWJK_A---------------------------------------------------

% Jacob Kers 2022
% hoofd geometrie en onderdelen: 
% wiel, doek, koord, elastiek

clc;

format short g
    close all;
    [wiel, doek, koord, materialen]=A001_Wielmaker_ontwerpen(ontwerp);

    N_full_blokslots=((wiel.N_stok/4)*2)-1;  %N=mid+top
    anglepersstrook=360/wiel.N_stok/2;
    radsperstrook=anglepersstrook*pi/180;
    hoogte(1)=wiel.R0_aanhaak*sin(radsperstrook/2);
    lengte(1)=2*wiel.R0_aanhaak*cos(radsperstrook/2);
    for strook_i=1:N_full_blokslots
        hoogte(strook_i+1)=wiel.R0_aanhaak*sin(radsperstrook/2+strook_i*radsperstrook);
        lengte(strook_i+1)=2*wiel.R0_aanhaak*cos(radsperstrook/2+strook_i*radsperstrook);
    end

    %% zet beeld op
    stroken_ruimte_H=([fliplr(diff(hoogte)) 2*hoogte(1) diff(hoogte)]');
    stroken_gestikt_H=stroken_ruimte_H-doek.tussenruimte;
    stroken_te_snijden_H=round(stroken_gestikt_H+2*doek.zoom_bovenonder);
    stroken_ruimte_L=([fliplr((lengte))  lengte(2:end)]');
    stroken_gestikt_L=stroken_ruimte_L-2*wiel.zijruimte;  %vanaf bovenblok
    switch doek.zijzoomstijl
        case 'omzoom';   stroken_te_snijden_L=round(stroken_gestikt_L+2*doek.zoom_buisjes);
        case 'doorloop'; stroken_te_snijden_L=round(2*stroken_gestikt_L+2*doek.zoom_buisjes);
    end
    %ring
    image_size=round(2*wiel.R0*1.2);  %image maat
    template_im=zeros(image_size,image_size)+1;
    [XX,YY]=meshgrid(1:image_size, 1:image_size);
    RR=((XX-image_size/2).^2+((YY-image_size/2).^2)).^0.5;
        
 
    

    %% buisjes
    a0=0;
    for ix=1:wiel.N_stok
        busje.ai(ix)=a0+(ix-1)*radsperstrook*2;
        busje.x(ix)=image_size/2+wiel.R0*cos(busje.ai(ix));
        busje.y(ix)=image_size/2+wiel.R0*sin(busje.ai(ix));
        %plot(busje.x,busje.y, 'ksq', 'MarkerSize', 4, 'MarkerFaceColor', 'y');
    end

    %% blokjes
    a0=radsperstrook/2;
    for ix=1:2*wiel.N_stok
        blokjes.ai(ix)=a0+(ix-1)*radsperstrook;
        blokjes.x(ix)=wiel.R0*cos(blokjes.ai(ix));
        blokjes.y(ix)=wiel.R0*sin(blokjes.ai(ix));
        %plot(image_size/2+blokjes.x,image_size/2+blokjes.y, 'ko', 'MarkerSize', 5,'MarkerFaceColor', 'w');
    end

    %% haakpunten (=koordcontact, iets naar binnen)
    haakpunten=blokjes; %transfer values
    a0=radsperstrook/2;
    for ix=1:2*wiel.N_stok
        haakpunten.ai(ix)=a0+(ix-1)*radsperstrook;
        haakpunten.x(ix)=wiel.R0_aanhaak*cos(haakpunten.ai(ix));
        haakpunten.y(ix)=wiel.R0_aanhaak*sin(haakpunten.ai(ix));
        %plot(image_size/2+haakpunten.x,image_size/2+haakpunten.y, 'bx', 'MarkerSize', 5,'MarkerFaceColor', 'w');
    end

    %% voorspanners
    voorspanners_werklengte=[];
    switch koord.voorspanners.stijl
        case 'centraal'
            koord.voorspanners.werkstraal=wiel.R0-voorspanners.centrummarge/2;
            for ix=1:2*wiel.N_stok
                x0=image_size/2+haakpunten.x(ix);
                y0=image_size/2+haakpunten.y(ix);
                ai_mid_i=busje.ai(ceil(ix/2))+radsperstrook;
                x1=image_size/2+(wiel.R0-koord.voorspanners.werkstraal)*cos(ai_mid_i);
                y1=image_size/2+(wiel.R0-koord.voorspanners.werkstraal)*sin(ai_mid_i);    
                voorspanners_werklengte(ix,1)=2*((x1-x0)^2+(y1-y0)^2)^0.5;
                %plot([x0 x1],[y0 y1], 'r--', 'LineWidth', 1);
            end
        case 'verticaal'
            LB=length(haakpunten.x);
            for ix=1:wiel.N_stok
                x0=image_size/2+haakpunten.x(ix);
                y0=image_size/2+haakpunten.y(ix);
                x1=image_size/2+haakpunten.x(LB-ix+1);
                y1=image_size/2+haakpunten.y(LB-ix+1);    
                voorspanners_werklengte(ix,1)=2*((x1-x0)^2+(y1-y0)^2)^0.5;
                %plot([x0 x1],[y0 y1], 'r--', 'LineWidth', 1);
            end
    end
    knoopextra=koord.voorspanners.paalsteek;
    voorspanners_kniplengte=voorspanners_werklengte+2*(knoopextra);
    %% midstrook:
    strook_i=1;
    x_R=image_size/2+lengte(1)/2-wiel.zijruimte;
    x_L=image_size/2-lengte(1)/2+wiel.zijruimte;
    y_T=image_size/2+hoogte(1)-doek.tussenruimte/2;
    y_B=image_size/2-hoogte(1)+doek.tussenruimte/2;
    %plot_rectangle(x_R, x_L, y_T,y_B);
    LTRB=[x_L y_T x_R y_B]-image_size/2;
    %collect:
    all_LTRB=[strook_i LTRB];
    bungeelengtes=zeros(doek.N_stroken,1);
    koordlengtes=zeros(doek.N_stroken,1);
    rekking=zeros(doek.N_stroken,1);
    spankracht=zeros(doek.N_stroken,1);
    mid_i=round((doek.N_stroken-1)/2)+1;

    [L_koord, rek, kg_nodig, L_bungee]=calc_and_plot_koordlengte(strook_i,LTRB, wiel, doek, koord, blokjes, haakpunten,  image_size, 0);

    bungeelengtes(mid_i)=L_bungee;
    koordlengtes(mid_i)=L_koord;
    rekking(mid_i)=rek;
    spankracht(mid_i)=kg_nodig;

    %% hoekpunten stroken boven-onder
    for strook_i=2:N_full_blokslots+1-doek.skips
        x_R=image_size/2+lengte(strook_i)/2-wiel.zijruimte;
        x_L=image_size/2-lengte(strook_i)/2+wiel.zijruimte;
        %boven
        y_T1=image_size/2+(hoogte(strook_i)-doek.tussenruimte/2);
        y_B1=image_size/2+(hoogte(strook_i-1)+doek.tussenruimte/2);
        %onder
        y_T2=image_size/2-(hoogte(strook_i)-doek.tussenruimte/2);
        y_B2=image_size/2-(hoogte(strook_i-1)+doek.tussenruimte/2);

        LTRB1=[x_L y_T1 x_R y_B1]-image_size/2;
        LTRB2=[x_L y_T2 x_R y_B2]-image_size/2;
        if x_R-x_L>0
            plot_rectangle(x_R, x_L, y_T1,y_B1);
            plot_rectangle(x_R, x_L, y_T2,y_B2);
            all_LTRB=[  [strook_i LTRB1];
                        all_LTRB;
                        [strook_i LTRB2]];
        end
        
        %onder:
        [L_koord, rek,kg_nodig,L_bungee]=calc_and_plot_koordlengte(strook_i,LTRB1, wiel, doek, koord, blokjes, haakpunten, image_size,0);        
        bungeelengtes(mid_i+strook_i-1)=L_bungee;
        koordlengtes(mid_i+strook_i-1)=L_koord;
        rekking(mid_i+strook_i-1)=rek;
        spankracht(mid_i+strook_i-1)=kg_nodig;
        %boven:
        [L_koord, rek,kg_nodig]=calc_and_plot_koordlengte(strook_i,LTRB2, wiel, doek, koord, blokjes, haakpunten, image_size,0);
        bungeelengtes(mid_i-strook_i+1)=L_bungee;
        koordlengtes(mid_i-strook_i+1)=L_koord;
        rekking(mid_i-strook_i+1)=rek;
        spankracht(mid_i-strook_i+1)=kg_nodig;
    end
    alle_voorspanners=round(voorspanners_kniplengte(1:length(stroken_te_snijden_L)))/10;

    if floor(wiel.N_stok/2)~=wiel.N_stok/2  %oneven
        Lcor=2;
    else
        Lcor=1;
    end

    snijplan=....
        [stroken_te_snijden_L/10 ...
         stroken_te_snijden_H/10 ...
         round(koordlengtes(Lcor:end))/10 ...
         round(bungeelengtes(Lcor:end))/10 ...
         round(rekking(Lcor:end)) ...
         round(10*spankracht(Lcor:end))/10 ...
         alle_voorspanners ...
         round(stroken_gestikt_L)/10 ...
         round(stroken_gestikt_H)/10];

    %% snijplan
    snijplan=snijplan(1+doek.skips:end-doek.skips, :);
    totalen=sum(snijplan);

    %lijnwerk
    disp('wiel');
    disp(wiel);
    disp('doek');
    disp(doek);
    disp('koord');
    disp(koord);
    disp('canv_knipL_canv_knipH_knipkoord_knipbungee_rek%_kg_knipvoorspanners_verflengte_buisjeshoogte');
    disp(snijplan);
    disp('totalen')
    disp(totalen)
    
    %% re-plot to allow processing canvas with coordinates
    close all;
    % plot ring
    image_size=round(2*wiel.R0*1.2);  %image maat
    [XX,YY]=meshgrid(1:image_size, 1:image_size);
    %mask:
    mask=0*XX;
    [N_str,~]=size(all_LTRB);
    for strook_i=1:N_str
        x_L=round(all_LTRB(strook_i,2)+image_size/2);
        y_T=round(all_LTRB(strook_i,3)+image_size/2);
        x_R=round(all_LTRB(strook_i,4)+image_size/2);
        y_B=round(all_LTRB(strook_i,5)+image_size/2);
        %sorting...
        lox=min([x_L x_R]);
        hix=max([x_L x_R]);
        loy=min([y_T y_B]);
        hiy=max([y_T y_B]);
        mask(loy:hiy, lox:hix)=1;
    end
    
    
    %ring:
    RR=((XX-image_size/2).^2+((YY-image_size/2).^2)).^0.5;
    %rgb_im=repmat(template_im, 1 ,1, 3);
    stroken_im=double(imread('stroken_image.jpg'));
    rgb_im=(Deform_it(stroken_im,image_size,image_size));
    for cli=1:3       
        buf_im=rgb_im(:,:,cli);
        maxval=max(buf_im(:));
        buf_im=buf_im.*uint8(mask);
        buf_im(buf_im==0)=maxval;
        buf_im(((RR<wiel.R0+wiel.rim/2) & (RR>wiel.R0-wiel.rim/2)))=0;       
        rgb_im(:,:,cli)=buf_im;        
    end
    %adapt stroken
    
    
    for ii=1:N_str
        strook_i=all_LTRB(strook_i,1);
        x_L=round(all_LTRB(strook_i,2)+image_size/2);
        y_T=round(all_LTRB(strook_i,3)+image_size/2);
        x_R=round(all_LTRB(strook_i,4)+image_size/2);
        y_B=round(all_LTRB(strook_i,5)+image_size/2);
        plot_rectangle(x_R, x_L, y_T,y_B);
        
    end
    
    
    
    
    
    figure;
    imshow(rgb_im); 
        colormap bone; shading flat; 
        axis equal; axis tight;     axis off ;    hold on;    
    %plot busjes
     plot(busje.x,busje.y, 'ksq', 'MarkerSize', 4, 'MarkerFaceColor', 'y');
     plot(image_size/2+blokjes.x,image_size/2+blokjes.y, 'ko', 'MarkerSize', 5,'MarkerFaceColor', 'w');
     plot(image_size/2+haakpunten.x,image_size/2+haakpunten.y, 'bx', 'MarkerSize', 5,'MarkerFaceColor', 'w'); 
     %plot voorspanners
     for ix=1:2*wiel.N_stok
        x0=image_size/2+haakpunten.x(ix);
        y0=image_size/2+haakpunten.y(ix);
        x1=image_size/2+haakpunten.x(LB-ix+1);
        y1=image_size/2+haakpunten.y(LB-ix+1);    
        plot([x0 x1],[y0 y1], 'r--', 'LineWidth', 1); 
     end
     
    %plot stroken
    [N_str,~]=size(all_LTRB);
    for strook_i=1:N_str
        x_L=all_LTRB(strook_i,2)+image_size/2;
        y_T=all_LTRB(strook_i,3)+image_size/2;
        x_R=all_LTRB(strook_i,4)+image_size/2;
        y_B=all_LTRB(strook_i,5)+image_size/2;
        plot_rectangle(x_R, x_L, y_T,y_B);
        LTRB=all_LTRB(strook_i,2:end);
        strook_i=all_LTRB(strook_i,1);
        calc_and_plot_koordlengte(strook_i,LTRB, wiel, doek, koord, blokjes, haakpunten,  image_size,1);
    end
    
     title(Replace_underscores([ontwerp, ' : ', koord.doekspanners.stijl, '; ' num2str(wiel.N_stok), ' blokparen']));
    
    
    %% save: plot en tabel
    outpath=swap_path('Dropbox\JK_Art_recent\Continuous\matlab_art_output\2023_Wielmaker\');
    saveas(gcf,[outpath,'Wielontwerpen\', ontwerp, '.jpg']);
    ColNames=[{'canv_knipL'} , {'canv_knipH'}, {'knipkoord'} ,{'knipbungee'},...
              {'rek%'}, {'kg'}, {'knipvoorspanners'}, {'zichtbare lengte'}, {'buisjes_hoogte'}];
    xlswrite([outpath,'Wielontwerpen\', ontwerp, '_maten.xlsx'], ColNames,'snijplan per strook','A1');
    xlswrite([outpath,'Wielontwerpen\', ontwerp, '_maten.xlsx'], snijplan, 'snijplan per strook','A2');
    xlswrite([outpath,'Wielontwerpen\', ontwerp, '_maten.xlsx'], ColNames,'snijplan totalen','A1');
    xlswrite([outpath,'Wielontwerpen\', ontwerp, '_maten.xlsx'], totalen, 'snijplan totalen','A2');

    %wrap up all properties

    [wiel_cat,wiel_namen,wiel_col]=get_fields(wiel, 'wiel');
    [doek_cat,doek_namen,doek_col]=get_fields(doek, 'doek');
    [koord_wiel_cat,koord_wiel_namen,koord_wiel_col]=get_fields(koord.voorspanners, 'voorspanners');
    [koord_doek_cat,koord_doek_namen,koord_doek_col]=get_fields(koord.doekspanners, 'doekspanners');

    hrdrs=[{'categorie'},{'eigenschap'}, {'value'}];
    cats=[wiel_cat; doek_cat; koord_wiel_cat; koord_doek_cat];
    props=[wiel_namen ; doek_namen; koord_wiel_namen; koord_doek_namen ];
    vals=[wiel_col ; doek_col ;koord_wiel_col ;koord_doek_col];

    xlswrite([outpath,'Wielontwerpen\', ontwerp, '_maten.xlsx'], hrdrs,'eigenschappen','A1');
    xlswrite([outpath,'Wielontwerpen\', ontwerp, '_maten.xlsx'], cats,'eigenschappen','A2');
    xlswrite([outpath,'Wielontwerpen\', ontwerp, '_maten.xlsx'], props,'eigenschappen','B2');
    xlswrite([outpath,'Wielontwerpen\', ontwerp, '_maten.xlsx'], vals,'eigenschappen','C2');


function [wiel_cat, wiel_namen,wiel_col]=get_fields(wiel,naam);
wiel_namen=fieldnames(wiel);
wiel_cat=[];
wiel_col=[{}];
for ii=1: length(wiel_namen)
    fieldname=wiel_namen{ii};
    
    val=(getfield(wiel,fieldname));    
    if isnumeric(val), val=round(100*val)/100; end  %2 decimalen
    wiel_col{ii,1}=val;   
    wiel_cat{ii,1}=naam;
end



