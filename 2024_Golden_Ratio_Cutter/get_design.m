function GR=get_design(idx);
% collect imagery

%defaults:
GR.phi=(1+5^0.5)/2;
GR.squ_favor_LS=1000;  %1000;  %5 is okay %1 to not favor
GR.max_depth=-5;   % power of phi, sets smallest square to split
GR.max_areas=200;
GR.sigmas=6;  %for treshold; lower is deeper iteration
GR.fakenoise=0;  %for treshold; for smooth images
GR.conversion_size=1987;  %translate largest short axis to cut
GR.conversion_phi=0;   %short axis of largest object

cur_code=pwd; cd .. ; main_code_path=pwd; addpath([main_code_path '\tools']);
cd(cur_code);
GR.inpath=swap_path('Dropbox\JK_Art_recent\Continuous\matlab_art_output\2024_Golden_Ratio_Cutter\input\');      
GR.outpath=swap_path('Dropbox\JK_Art_recent\Continuous\matlab_art_output\2024_Golden_Ratio_Cutter\output\');   
GR.runID=['_run_', datestr(now,'yyyy_mm_dd_HH_MM_SS')];

switch idx
    case 1
        GR.FileName='LetterJee.jpg';
        GR.size0=[0,0];   
        GR.SQ0=1;
        GR.max_depth=-5;   % power of phi, sets smallest square to split
        GR.max_areas=500;
        GR.sigmas=30;  %for treshold; lower is deeper iteration
        GR.counterfit_it=0;
    case 2
        GR.FileName='Murad Hassil.jpg';
        GR.size0=[0,-1];   
        GR.SQ0=0;
        GR.conversion_size=1228;  %translate largest short axis to cut
        GR.max_depth=-6;   % power of phi, sets smallest square to split
        GR.max_areas=300;
        GR.sigmas=10;  %for treshold; lower is deeper iteration 
        GR.counterfit_it=0;
    case 2.1
        GR.FileName='Murad Hassil_sq.jpg';
        GR.size0=[0,0];   
        GR.SQ0=1;
        GR.conversion_size=1228;  %translate largest short axis to cut
        GR.max_depth=-5;   % power of phi, sets smallest square to split
        GR.max_areas=300;
        GR.sigmas=2;  %for treshold; lower is deeper iteration
        GR.counterfit_it=0;
    case 3
        GR.FileName='2020_09_10 Noordwijk Veldje.jpg';
        GR.size0=[0,0];   
        GR.SQ0=1;
        GR.counterfit_it=0;
    case 4
        GR.FileName='2018_12_16 Frankendael Revisit_sq.jpg';
        GR.size0=[0,0];   
        GR.SQ0=1;
        GR.max_depth=-6;   % power of phi, sets smallest square to split
        GR.max_areas=200;
        GR.sigmas=5;  %for treshold; lower is deeper iteration
        GR.counterfit_it=0;
    case 5
        GR.FileName='KatwijkKerk_sq_smz1.jpg';
        GR.size0=[0,0];   
        GR.SQ0=1;
        GR.max_depth=-6;   % power of phi, sets smallest square to split
        GR.max_areas=200;
        GR.sigmas=3;  %for treshold; lower is deeper iteration
        GR.fakenoise=10;
        GR.counterfit_it=0;
    case 6
        GR.FileName='Noordveen.jpg';
        GR.size0=[0,0];   
        GR.SQ0=1;
        GR.max_depth=-5;   % power of phi, sets smallest square to split
        GR.max_areas=200;
        GR.sigmas=3;  %for treshold; lower is deeper iteration
        GR.fakenoise=0;
        GR.counterfit_it=0;
    case 7
        GR.FileName='strandje_avond_LS.jpg';
        GR.size0=[0,-1];   
        GR.SQ0=0;
        GR.conversion_size=1228;  %translate largest short axis to cut
        GR.max_depth=-6;   % power of phi, sets smallest square to split
        GR.max_areas=300;
        GR.sigmas=5;  %for treshold; lower is deeper iteration
        GR.counterfit_it=0;
   case 8
        GR.FileName='Boom1.jpg';
        GR.size0=[0,0];   
        GR.SQ0=1;
        GR.conversion_size=1228;  %translate largest short axis to cut
        GR.max_depth=-6;   % power of phi, sets smallest square to split
        GR.max_areas=30;
        GR.sigmas=7;  %for treshold; lower is deeper iteration  
        GR.fakenoise=0;
        GR.squ_favor_LS=1;  %1000;  %5 is okay %1 to not favor
        GR.counterfit_it=0;
    case 9
        GR.FileName='2015_11_22 Octopus_sq.jpg';
        GR.size0=[0,0];   
        GR.SQ0=1;
        GR.conversion_size=1228;  %translate largest short axis to cut
        GR.max_depth=-5;   % power of phi, sets smallest square to split
        GR.max_areas=30;
        GR.sigmas=3;  %for treshold; lower is deeper iteration
        GR.counterfit_it=0;
    case 10
        GR.FileName='willemsbrug.jpg';
        GR.size0=[0,0];   
        GR.SQ0=1;
        GR.conversion_size=758;  %translate largest short axis to cut
        GR.max_depth=-5;   % power of phi, sets smallest square to split
        GR.max_areas=30;
        GR.sigmas=7;  %for treshold; lower is deeper iteration  
        GR.fakenoise=0;
        GR.squ_favor_LS=1;  %1000;  %5 is okay %1 to not favor
        GR.counterfit_it=1; %if 1, take the worst split to avoid peallellisms
    case 11
        GR.FileName='palm_bw.jpg';
        GR.size0=[-1,0];   
        GR.SQ0=0;
        GR.conversion_size=758;  %translate largest short axis to cut
        GR.max_depth=-5;   % power of phi, sets smallest square to split
        GR.max_areas=30;
        GR.sigmas=2;  %for treshold; lower is deeper iteration  
        GR.fakenoise=0;
        GR.squ_favor_LS=1;  %1000;  %5 is okay %1 to not favor
        GR.counterfit_it=0; %if 1, take the worst split to avoid peallellisms
    case 12
        GR.FileName='Quest for the Synthetic Cell2.jpg';
        GR.size0=[0,0];   
        GR.SQ0=1;
        GR.conversion_size=1228;  %translate largest short axis to cut
        GR.max_depth=-4;   % power of phi, sets smallest square to split
        GR.max_areas=30;
        GR.sigmas=5;  %for treshold; lower is deeper iteration  
        GR.fakenoise=2;
        GR.squ_favor_LS=1;  %1000;  %5 is okay %1 to not favor
        GR.counterfit_it=1; %if 1, take the worst split to avoid peallellisms
end
%post-process
GR.conversion_unit=GR.conversion_size*GR.phi.^GR.conversion_phi;
