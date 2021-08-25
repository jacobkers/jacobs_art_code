function artname=clean_artname(artname, thistheme);
%remove specific words from name
if nargin<2
    artname= '2010_00_00 NoordwijkSchilderfestival_NW35';
    thistheme.story_code='NWS';
end
rmWords=[{''}];
rpWords=[{''}]; 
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