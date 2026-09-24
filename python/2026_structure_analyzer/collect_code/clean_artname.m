function artname=clean_artname(artname, thistheme);
%remove specific words from name
%if thistheme is provided, cleaning is selctive, otherwise general
rmWords=[{''}];
rpWords=[{''}]; 

%% general replacement:
if nargin ==1  
    translator=[...
{'HumanCopies'},  {'HC'};        
{'Model H BK49'},  {'M_BK49'}; 
{'Rugpijn BK49'},  {'Rp_BK49'}; 
{'RomaniaFundRaise'},  {'RoFu'};
{'Dana'},  {'DMB'};
{'Tablet Ink_Scape_Ink'},  {'Inkscape'}; 
{'aq_Terschel2'},  {'agTsch'};
{'Rietveld Dimester1'},  {'RV1'};
{'Rietveld Dimester2}'},  {'RV2'};
{'Wackers1_Osinga_Lokatie'},  {'Wck1_WO'};
{'Wackers1_VanAmstel_Lokatie'},  {'Wck1_HvA'};
{'Wackers1_VanDerSchoor_Perspectief'},  {'Wck1_RSch'};
{'Wackers1_Somos_ModelPortret}'},  {'Wck1_GS'};
{'Wackers1_Welbergen_Atelier'},  {'Wck1_MW'};
{'Wackers1_Vrolijk_Atelier'},  {'Wck1_CV'};
{'Wackers2_Vluggen_ModelPortret'},  {'Wck2_CV'}; 
{'Wackers2_Somos_ModelPortret'},  {'Wck2_GS'}; 
{'Wackers2_DeBie_Lokatie'},  {'Wck2_dB'};
{'Wackers2_GastDocenten'},  {'Wck2_GDc'};
{'Wackers2_VanAmstel_Lokatie'},  {'Wck2_HvA'};
{'Wackers2_Vluggen_Lokatie'},  {'Wck2_CV'};
{'Wackers3_Gastdocenten'},  {'Wck2_GDc'};
{'Wackers3_Welbergen_ModelPortret'},  {'Wck3_MW'};
{'Wackers3_Vorstman_LokatieAtelier'},  {'Wck3_RV'};
{'Wackers4_Welbergen_Atelier'},  {'Wck4_MW'};
{'Wackers4_Vorstman_Atelier'},  {'Wck4_RV'};
{'Wackers4_Somos_ModelPortret'},  {'Wck4_GS'}; 
{'Wackers40_Tentamen_Portret'},  {'Wck4_Tnt'}; 
{'Wackers40_Tentamen_KopieParijs'},  {'Wck_TnT'};
{'Wackers40_Tentamen_Stilleven'},  {'Wck_TnT'};
{'Wackers40_Tentamen_Lokatie'},  {'Wck_TnT'};
];


 rmWords=translator(:, 1)';
 rpWords=translator(:, 2)';
end

%% context-specific replacement:
    if nargin==2
        switch thistheme.story_code 
            case'Zut20'   
                rmWords=[{'Zutphen'}];
                rpWords=[{''}];  
            case 'Klo21'    
                rmWords=[{'Kloostertuin'}]; 
                rpWords=[{''}];  
            case 'IrCL19'  
                rmWords=[{'Kilrelig'}];
                rpWords=[{''}];  
            case 'KATW'    
                rmWords=[{'Katwijk'}];   
                rpWords=[{''}];  
            case 'NWS'     
                rmWords=[{'Noordwijk Schilderfestival'},{'NoordwijkSchilderfestival'},{'Noordwijk'} {'  '}];
                rpWords=[{''},{''},{'Nw'},{' '}]; 
                dum=1;
            case 'Laz11' 
                rmWords=[{'Lanzarote'}];
                rpWords=[{''}];  
            case 'Fra11'
                rmWords=[{'France'}];
                rpWords=[{''}];  
            case 'IJs11'
                rmWords=[{'Iceland'}];
                rpWords=[{''}];  
            case 'TIJG'   
                rmWords=[{''}];
                rpWords=[{''}];    
            case 'SCIL'
                rmWords=[{'Scilly'}];
                rpWords=[{''}]; 
            case 'VELO'
                rmWords=[{'Vrij_Werk_Postkaarten_Kl'}];
                rpWords=[{''}];
            case 'NL'
                rmWords=[{'Kunst-In-DeParken-Apeldoorn'},...
                         {'Brand-BouwKunde-Delft'},...
                         {'0 Wackers3-Vorstman-LokatieAtelier'},...
                         {'DelftDrawings-2011 Delft'}];      
                rpWords=[{'KaP'},{'Bouwkunde'},{'WRV'},{'Delft'}];
            case 'B_Aqm12'  
                rmWords=[{'Vrij_Werk_Postkaarten_Kl'}, {'Sketch-Crawls-Sketchcrawl'}];
                rpWords=[{''}, {'SC'}];
    end
end
%replace patterns
for reps=1:3
    Lw=length(rmWords);
    for ii=1:Lw
        rm_pattern=char(rmWords{ii}); 
        L_rm=length(rm_pattern);
        rp_pattern= char(rpWords{ii}); 
        L_rp=length(rm_pattern);
        k = strfind(artname,rm_pattern);
        if ~isempty(k)
            if k>1
                artname=[artname(1:k-1) rp_pattern artname(k+L_rm:end)];
            else
                artname=[rp_pattern artname(k+L_rm+1:end)];
            end
        dum=1;   
        end
    end
end