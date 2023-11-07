function artname=clean_artname(artname, thistheme);
%remove specific words from name
%if thistheme is provided, cleaning is selctive, otherwise general
rmWords=[{''}];
rpWords=[{''}]; 

%% general replacement:
if 0 nargin ==1  
    translator=[...
{'Model H BK49'},  {'M_BK49'}; 
{'Rugpijn BK49'},  {'Rp_BK49'}; 
{'Tablet Ink-Scape-Ink'},  {'Inkscape'}; 
{'Wackers4-Somos-ModelPortret'},  {'Wck4_Sm'}; 
{'Wackers40-Tentamen-Portret'},  {'WckTent'}; 
{'Wackers40-Tentamen-KopieParijs'},  {'Wck_Paris'}; 
{'RomaniaFundRaise'},  {'RoFu'}; 
{'Wackers3-Welbergen-ModelPortret'},  {'Wck3_Wb'}; 
{'Wackers2-Vluggen-ModelPortret'},  {'Wck2_Vl'}; 
{'Wackers2-Somos-ModelPortret'},  {'Wck2_Sm'}; 
{'Wackers2-DeBie-Lokatie'},  {'Wck2_dB'}];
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