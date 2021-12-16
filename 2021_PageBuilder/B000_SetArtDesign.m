function ArtDesign=B000_SetArtDesign(initval)
%This function collects the 'rules for a certain design of my RandomWalks
%These rules are written as text to the trial run version
%Jacob Kers 2017.

% 1) Build a picture list:
% Start with: fill the 'landscapestock' directory and adapt the 'multilanes' info file
% 
% Open Get_Props.m; check the path and run it. 
% Program collects& stores image property list for quick building of pattern. 
% Also loads the 'Multilanes' excel that tells which works cover more than one strip.
% Be sure to update this one!
% If pattern is nice, real images can be pasted in same pattern (more time consuming)
% 
% 2) Tune art below; run FotoPrintMaker_RandomPicWalker
% 4) program will create a place pattern and show&save the result
%  Build_picture_from_blocks
% 5) Run Build_picture_from_pre_madelist; loads a user-set output file, runds
% Build_picture_from_blocks; note the per-strip resolution value.
% Inside, output background color is set. line 7: 150 creates blue

ArtDesign.outpath=initval.outpath;  
ArtDesign.Type='Quicktest';  %Chapters(ch_i).Sections(sc_i)
switch initval.catalogue
    case 'Manual', ArtDesign.Type='Quicktest';
end

switch ArtDesign.Type
    case 'CatalogHoutHavens'
        %Above sets amount of strips to be placed; following, global image lay
        ArtDesign.AspectRatioImage=1.5;  %as it says; >1 is landscape
        ArtDesign.BackGroundColor=[255 255 255];  %white    
        ArtDesign.startpos='center';
        ArtDesign.place_order='MPF';  %M=multi;P=pano; F=filler
        ArtDesign.add_lines=0;
        switch initval.style
            case 'artwork'
            %settings for the relative abundance of works ('regular' panoramas,
            %'multilane' assemblies and 'fillers' small-aspectratio single works 
            ArtDesign.ImageFillFraction=0.3;  %sets amount of free space, <1 is more white
            ArtDesign.Nmulti=1000;      %multilane, of ~40
            ArtDesign.Npano=200;       %panos, of 302
            ArtDesign.Nfillers=300;    %small ones, of 206
            ArtDesign.MSkips=0;        %randomly 'decimated' designs; 0=full
            ArtDesign.PSkips=0;        %randomly 'decimated' designs; 0=full  
            ArtDesign.FSkips=0;        %randomly 'decimated' designs; 0=full 
            case 'catalogue'
            ArtDesign.lanes_per_page=[]; 
        end
    case 'Quicktest'       
        %global image layout
        %ArtDesign.AspectRatioImage=2.42;%  *1.618;  %as it says; >1 is landscape       
        ArtDesign.AspectRatioImage=2.1875; %1.66;
        ArtDesign.BackGroundColor=[255 255 255];  %white
        ArtDesign.startpos='BM';  %bottom middle
        ArtDesign.place_order='AsIs';  %M=multi;P=pano; F=filler
        ArtDesign.add_lines=0;
        
        switch initval.style
            case 'artwork'
                %relevant for initval.style='artwork': sets artwork size
                %settings for the relative abundance of works ('regular' panoramas,
                %'multilane' assemblies and 'fillers' small-aspectratio single works 
                ArtDesign.ImageFillFraction=0.7;  %for artwork: sets amount of free space, <1 is more white
                ArtDesign.Nmulti=1000;      %multilane, of ~40
                ArtDesign.Npano=200;       %panos, of 302
                ArtDesign.Nfillers=300;    %small ones, of 206
                ArtDesign.MSkips=0;        %randomly 'decimated' designs; 0=full
                ArtDesign.PSkips=0;        %randomly 'decimated' designs; 0=full  
                ArtDesign.FSkips=0;        %randomly 'decimated' designs; 0=full  
             case 'catalogue'
                ArtDesign.lanes_per_page=initval.cat_presetlanes;  %includes margins
                ArtDesign.Nmulti=10000;      %multilane, of ~40
                ArtDesign.Npano=20000;       %panos, of 302
                ArtDesign.Nfillers=30000;    %small ones, of 206
                ArtDesign.MSkips=0;        %randomly 'decimated' designs; 0=full
                ArtDesign.PSkips=0;        %randomly 'decimated' designs; 0=full  
                ArtDesign.FSkips=0;        %randomly 'decimated' designs; 0=full 
        end
 case 'Deep Blue Sky' 
        %global image layout
        ArtDesign.AspectRatioImage=1; 
        ArtDesign.BackGroundColor=[0 0 90]; %deep blue [220 220 255]; %light blue
        ArtDesign.startpos='center';
        ArtDesign.place_order='MPF';  %M=multi;P=pano; F=filler
        ArtDesign.add_lines=0;
        switch initval.style
            case 'artwork'
            %relevant for initval.style='artwork': sets artwork size
            %settings for the relative abundance of works ('regular' panoramas,
            %'multilane' assemblies and 'fillers' small-aspectratio single works  
            ArtDesign.ImageFillFraction=0.7; 
            ArtDesign.Nmulti=20;              
            ArtDesign.Npano=150;      
            ArtDesign.Nfillers=300;           
            ArtDesign.MSkips=1;        %randomly 'decimated' designs; 0=full
            ArtDesign.PSkips=1;        %randomly 'decimated' designs; 0=full  
            ArtDesign.FSkips=1;        %randomly 'decimated' designs; 0=full
        case 'catalogue'
            ArtDesign.lanes_per_page=[];  
        end
end