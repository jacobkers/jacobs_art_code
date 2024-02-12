function GoldenRatio_2024

%defaults:
GR.phi=(1+5^0.5)/2;
GR.squ_favor_LS=1000;
GR.max_depth=-5;   % power of phi, sets smallest square to split
GR.max_areas=200;
GR.sigmas=6;  %for treshold; lower is deeper iteration
GR.fakenoise=0;  %for treshold; for smooth images
GR.conversion_size=1987;  %translate largest short axis to cut
GR.conversion_phi=0;   %short axis of largest object
GR.conversion_unit=GR.conversion_size*GR.phi.^GR.conversion_phi;
close all;
cur_code=pwd; cd .. ; main_code_path=pwd; addpath([main_code_path '\tools']);
cd(cur_code);
GR.inpath=swap_path('Dropbox\JK_Art_recent\Continuous\matlab_art\2024_Golden_Ratio_Cutter\input\');      

%% collect imagery
switch 5.5
    case 1
        GR.FileName='LetterJee.jpg';
        GR.size0=[0,0];   
        GR.SQ0=1;
        GR.max_depth=-5;   % power of phi, sets smallest square to split
        GR.max_areas=500;
        GR.sigmas=30;  %for treshold; lower is deeper iteration
    case 2
        GR.FileName='LetterJee_tilt.jpg';
        GR.size0=[0,0]; 
        GR.SQ0=1;
        GR.max_depth=-10;   % power of phi, sets smallest square to split
        GR.max_areas=500;
        GR.sigmas=2;  %for treshold; lower is deeper iteration
    
    case 4
        GR.FileName='2020_09_10 Noordwijk Veldje.jpg';
        GR.size0=[0,0];   
        GR.SQ0=1;
    case 5
        GR.FileName='2019_03_25 Kloostertuin Kers B.jpg';
        GR.size0=[0,0];   
        GR.SQ0=1;
        GR.max_depth=-5;   % power of phi, sets smallest square to split
        GR.max_areas=300;
        GR.sigmas=6;  %for treshold; lower is deeper iteration
        GR.fakenoise=0;   
    case 5.5
        GR.FileName='2017_09_07 Murad Hassil Blokjes_GRL.jpg';
        GR.size0=[0,-1];   
        GR.SQ0=0;
        GR.max_depth=-6;   % power of phi, sets smallest square to split
        GR.max_areas=300;
        GR.sigmas=6;  %for treshold; lower is deeper iteration
        GR.fakenoise=0;   
    case 6
        GR.FileName='2018_12_16 Frankendael Revisit_sq.jpg';
        GR.size0=[0,0];   
        GR.SQ0=1;
        GR.max_depth=-6;   % power of phi, sets smallest square to split
        GR.max_areas=200;
        GR.sigmas=5;  %for treshold; lower is deeper iteration
    case 7
        GR.FileName='KatwijkKerk_sq_smz1.jpg';
        GR.size0=[0,0];   
        GR.SQ0=1;
        GR.max_depth=-6;   % power of phi, sets smallest square to split
        GR.max_areas=200;
        GR.sigmas=3;  %for treshold; lower is deeper iteration
        GR.fakenoise=10;
    case 8
        GR.FileName='Noordveen.jpg';
        GR.size0=[0,0];   
        GR.SQ0=1;
        GR.max_depth=-4;   % power of phi, sets smallest square to split
        GR.max_areas=200;
        GR.sigmas=3;  %for treshold; lower is deeper iteration
        GR.fakenoise=0;    
   case 9
        GR.FileName='Beeld_4.jpeg';
        GR.size0=[0,-1];   
        GR.SQ0=0;
        GR.max_depth=-6;   % power of phi, sets smallest square to split
        GR.max_areas=300;
        GR.sigmas=6;  %for treshold; lower is deeper iteration
        GR.fakenoise=0;    
end
source=strcat(GR.inpath,GR.FileName); 
savename=GR.FileName(1:end-4);
im0=imread(source); 
im=double(im0)+1;
tone_im=(mean(im,3));
[rr,cc]=size(tone_im);


tone_im=tone_im+GR.fakenoise*rand(rr,cc);
noise_estimate=std(diff(tone_im(:)))/2^0.5;
%noise_estimate=(max(gr_im(:))-min(gr_im(:)))/4;
GR.treshold=GR.sigmas*noise_estimate;

%check y correction:

GR.unit2pix=max([rr,cc]);
AR_real=(cc/rr);
AR_set=GR.phi^GR.size0(1)/GR.phi^GR.size0(2);
GR.vertcorrect=AR_set/AR_real;

%% set up first elemant:
Areas(1)=Init_area;
Areas(1).xy_phi(:,1)=[0; 0];
Areas(1).w_h_phi=GR.size0;
Areas(1).is_SQ=GR.SQ0;
if ~Areas(1).is_SQ
    Areas(1).is_landscape=(Areas(1).w_h_phi(1)>Areas(1).w_h_phi(2));
else
     Areas(1).is_landscape=[];
end


%% expand the list of areas
stop_it=0; 
while ~stop_it     
    new_Areas=Init_area;
    new_counter=0;
    [~,N_areas]=size(Areas);
    %disp(N_areas);
    for ai=1:N_areas 
        area=Areas(ai);
        new_multiplet=area; 
        
        okay2split=check_split(area,tone_im,GR);
        if okay2split
            if ~ area.is_SQ
                %try-run
                residu_list=[];
                for longcut=0:1
                    try_multiplet=Split_in_two(area,longcut); 
                    residu=eval_multiplet(try_multiplet,tone_im,GR);
                    residu_list=[residu_list; [residu, longcut]]; 
                end
                [~,worst_i]=max(residu_list(:,1));
                longcut=residu_list(worst_i,2);
                new_multiplet=Split_in_two(area,longcut); 
            else
                %try-run
                residu_list=[];
                for ax=1:2
                    for sh1=0:1
                        for sh2=0:1
                            try_multiplet=Split_in_three(area,[ax,sh1,sh2]);
                            residu=eval_multiplet(try_multiplet,tone_im,GR);
                            residu_list=[residu_list; [residu, ax,sh1,sh2]]; 
                        end
                    end
                end
                [~,worst_i]=max(residu_list(:,1));
                ax=residu_list(worst_i,2);
                sh1=residu_list(worst_i,3);
                sh2=residu_list(worst_i,4);
                new_multiplet=Split_in_three(area,[ax,sh1,sh2]);
            end
        end
        %append to area list:
        [~,n_areas]=size(new_multiplet);
        for nai=1:n_areas
            new_counter=new_counter+1;
            new_Areas(new_counter)=new_multiplet(nai);
        end                                 
    end  
    %compare old and new:
    [~,N_new_areas]=size(new_Areas);
    [~,N_areas]=size(Areas);    
    %limit or no change
    if N_areas>=GR.max_areas | N_new_areas==N_areas
        stop_it=1; 
    else
        Areas=new_Areas;
    end
end

Areas=sort_Areas(Areas);

%% calculate true sizes areas and show
figure(15);
subplot(2,2,1);
    imagesc(im0);
    title('original image');
    axis equal tight off;
subplot(2,2,2);
    plot(0,0); axis equal, hold on;
    [~,N_areas]=size(Areas);
    for ai=1:N_areas
        area=Areas(ai);
        [x_L,y_B,width,height]=translate_ID(GR, area);
        draw_rectangle(x_L,-y_B,width,-height);
    end
    title([num2str(N_areas) ' rectangles'])
subplot(2,2,3);
    split_im=build_split_image(im0,GR,Areas);
    imagesc(split_im);
    title('result');
    axis equal tight off;
subplot(2,2,4);
    [outdata,outheaders]=diagnose_areas(Areas, GR);

jpgname=['output\', savename, '.jpg'];
saveas(gcf,jpgname);
    
outdata=[outdata;sum(outdata)];   
%save:

excelname=['output\', savename, '.xlsx'];
xlswrite(excelname,outheaders,'sizes','A1');
xlswrite(excelname,outdata,'sizes','A2');


function Areas_def=Init_area
%set up area list:
init_depth=10;  %maximum power of phi to consider (can expand)
Areas_def=struct('w_h_phi',[]);
Areas_def.xy_phi=NaN*zeros(2,init_depth); %sums of phi^-n; [.. + .. +..] etc
Areas_def.w_h_phi=[];
Areas_def.is_SQ=[];
Areas_def.is_landscape=[];

function [x0,y0,width,height]=translate_ID(GR,area);
%calculate real values from expressions(phi)
w_phi=area.w_h_phi(1);
h_phi=area.w_h_phi(2);
%clean:
x_phi=area.xy_phi(1,~isnan(area.xy_phi(1,:)));
y_phi=area.xy_phi(2,~isnan(area.xy_phi(2,:)));
x_phi=x_phi((x_phi~=0));
y_phi=y_phi((y_phi~=0));
%sum poers of phi:
x0=0;
y0=0;
for ii=1:length(x_phi)
    x0=x0+GR.phi^x_phi(ii);
end
for ii=1:length(y_phi)
    y0=y0+GR.phi^y_phi(ii);
end
width=GR.phi^w_phi;
height=GR.phi^h_phi;
dum=1;

function draw_rectangle(x_L,y_B,width,height);
x_R=x_L+width;
y_T=y_B+height;
Lw=0.2;
plot([x_L x_L],[y_B y_T], 'r-','LineWidth', Lw);
plot([x_L x_R],[y_T y_T], 'r-','LineWidth', Lw);
plot([x_R x_R],[y_B y_T], 'r-', 'LineWidth', Lw);
plot([x_R x_L],[y_B y_B], 'r-', 'LineWidth', Lw);

axis tight

function okay2split=check_split(area, gr_im,GR);
    %check various limits
    depth=min(area.w_h_phi);
    too_deep=depth<=GR.max_depth;
    
    residu=eval_multiplet(area,gr_im,GR);
    noisy=residu>GR.treshold;
    okay2split=~too_deep & noisy;

function residu=eval_multiplet(areas,gr_im,GR)
%calculate weighted residual noise for a set of chosen rectangles
[~,n_areas]=size(areas);
[rr,cc]=size(gr_im);
orientation_score=[];
for mi=1:n_areas
    %coordinates based on GR ratio:
    [x_L,y_B,width,height]=translate_ID(GR, areas(mi));   
    %limits:
    lox=max([1 ceil(GR.unit2pix*x_L)]);
    hix=min([cc lox+floor(GR.unit2pix*width)]);
    loy=max([1 ceil(GR.vertcorrect*GR.unit2pix*y_B)]);
    hiy=min([rr loy+floor(GR.vertcorrect*GR.unit2pix*height)]);
    im_area=gr_im(loy:hiy,lox:hix);
    [rr1,cc1]=size(im_area);
    subarea(mi)=(rr1*cc1);
    orientation_score=[orientation_score areas(mi).is_landscape];
    subresidu(mi)=std(im_area(:));   
end
residu=(sum(subresidu.^2.*(subarea))/sum(subarea)).^0.5;
%IF a triplet, add a correction based on orientation
if n_areas==3 && nansum(orientation_score)==0 %portrait type, less favored
    residu=residu/GR.squ_favor_LS;
end
if n_areas==2 && nansum(orientation_score)==0 %portrait type, less favored
    residu=residu/GR.squ_favor_LS;
end


function split_im=build_split_image(im0,GR,areas)
    split_im=0*im0;
    BL=3;  %blackline
    [~,n_areas]=size(areas);
    [rr,cc,dd]=size(im0);
    for ai=1:n_areas
        [x_L,y_B,width,height]=translate_ID(GR, areas(ai));    
        %limit:
        lox=max([1 ceil(GR.unit2pix*x_L)]);
        hix=min([cc lox+floor(GR.unit2pix*width)]);
        loy=max([1 ceil(GR.vertcorrect*GR.unit2pix*y_B)]);
        hiy=min([rr loy+floor(GR.vertcorrect*GR.unit2pix*height)]);
        
        for clr=1:dd
            sub_area=im0(loy:hiy,lox:hix, clr);
            tone=median(sub_area(:));
            split_im(loy+BL:hiy-BL,lox+BL:hix-BL, clr)=tone;
        end
    end
    

        
function areas_sorted=sort_Areas(areas);
    sz=0;
    [~,n_areas]=size(areas);
    for ai=1:n_areas
        sz(ai)=(areas(ai).w_h_phi(1)+areas(ai).w_h_phi(1));
    end
    [~,idx]=sort(sz, 'descend');
    for ai=1:n_areas
        areas_sorted(ai)=areas(idx(ai));
    end

function [outdata,outheaders]=diagnose_areas(areas,GR)
        binax=(0:1:-GR.max_depth+2);
        [~,n_areas]=size(areas);
        sq_count=0; sq_sizes=[];
        
        gr_count=0; gr_sizes=[];
        gr_orientation=[];
 
        for ai=1:n_areas
            if areas(ai).is_SQ
                sq_count=sq_count+1;
                sq_sizes(sq_count)=-areas(ai).w_h_phi(1);
            else     
                gr_count=gr_count+1;
                gr_sizes(gr_count)=-min(areas(ai).w_h_phi);
                gr_orientation(gr_count)=areas(ai).is_landscape;
            end
        end
        hist_sq=hist(sq_sizes,binax);
        hist_gr=hist(gr_sizes,binax);
        %count landscapes per gr
        LS_per_size=0*binax;
        PO_per_size=0*binax;
        for ai=1:n_areas
            if areas(ai).is_landscape
                bin_ix=find(binax==-min(areas(ai).w_h_phi));
                LS_per_size(bin_ix)=LS_per_size(bin_ix)+1;
            end
            if areas(ai).is_landscape==0
                bin_ix=find(binax==-min(areas(ai).w_h_phi));
                PO_per_size(bin_ix)=PO_per_size(bin_ix)+1;
            end
            
        end
        bar(binax',hist_gr', 'b'); hold on;
        bar(binax+0.2',hist_sq', 'r'); hold on;
        title('sizes');
        ylabel('counts');
        xlabel('<size>, in phi^-n')
        legend('GR', 'SQ');
        %calculate sizes:
        %phi short axis long axis #squares #Grs
        outdata(:,1)=-binax;
        outdata(:,2)=floor(GR.phi.^-binax*GR.conversion_unit);     %short axis
        outdata(:,3)=hist_sq;
        outdata(:,4)=floor(GR.phi.^-(binax-1)*GR.conversion_unit); %long axis       
        outdata(:,5)=PO_per_size;
        outdata(:,6)=LS_per_size;
        outheaders=[{'phis'},{'square axis'},{'# squares'},{'long axis'},{'# GR-rectangles'}, {'GR_landscapes'}];;