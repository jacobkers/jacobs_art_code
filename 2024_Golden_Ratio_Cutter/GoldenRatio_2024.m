function GoldenRatio_2024
%Cut any image iteratively in squares and rectangles within the Golden
%Ratio series.
%Jacob Kers 2024
runID=['_run_', datestr(now,'yyyy_mm_dd_HH_MM_SS')];
designs=1:7;
designs=11;



for idx=1:length(designs)
    close all;
    design_index=designs(idx);
    GR=get_design(design_index);
    GR.runID=runID;  %override for batch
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
    Areas=Init_area;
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
                    if GR.counterfit_it
                        [~,pick_i]=max(residu_list(:,1)); %worst fit, cross contours
                    else
                        [~,pick_i]=min(residu_list(:,1));  %best fit, align w/contours
                    end
                    longcut=residu_list(pick_i,2);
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
                    if GR.counterfit_it
                        [~,pick_i]=max(residu_list(:,1)); %worst fit, cross contours
                    else
                        [~,pick_i]=min(residu_list(:,1));  %best fit, align w/contours
                    end
                    ax=residu_list(pick_i,2);
                    sh1=residu_list(pick_i,3);
                    sh2=residu_list(pick_i,4);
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
    [split_im, overlay_im]=build_split_image(im0,GR,Areas);
        subplot(2,2,3);       
        imagesc(split_im);
        title('result');
        axis equal tight off;
    subplot(2,2,4);
        [outdata,outheaders]=diagnose_areas(Areas, GR,0);
        subplot(2,2,4);       
        imagesc(overlay_im);
        title('overlay');
        axis equal tight off;
    jpgname=[GR.outpath, savename,GR.runID, '_overview.jpg'];
    saveas(gcf,jpgname);
    figure(16);
        imagesc(overlay_im);
        title('work image');
        axis equal tight off;
    jpgname=[GR.outpath, savename,GR.runID, '_work image.jpg'];
    saveas(gcf,jpgname);
    
    
    outdata=[outdata;sum(outdata)];   
    %save:
    label=[savename, '_N',num2str(N_areas), GR.runID];
    excelname=[GR.outpath, label, '.xlsx'];
    xlswrite(excelname,{label},'sizes','A1');
    xlswrite(excelname,outheaders,'sizes','A2');
    xlswrite(excelname,outdata,'sizes','A3');
end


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
axis equal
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


function [split_im, overlay_im]=build_split_image(im0,GR,areas)
    
    split_im=0*im0;
    [rr,cc,dd]=size(im0);
    split_im(:,:,1)=max(im0(:));
    overlay_im=split_im;
    
    BL=ceil(rr/200);  %blackline
    [~,n_areas]=size(areas);
    [rr,cc,dd]=size(im0);
    for ai=1:n_areas
        [x_L,y_B,width,height]=translate_ID(GR, areas(ai));    
        %limit:
        lox=max([1 ceil(GR.unit2pix*x_L)+BL]);
        hix=min([cc lox+floor(GR.unit2pix*width)-BL]);
        loy=max([1 ceil(GR.vertcorrect*GR.unit2pix*y_B)+BL]);
        hiy=min([rr loy+floor(GR.vertcorrect*GR.unit2pix*height)-BL]);
        
        for clr=1:dd
            sub_area=im0(loy:hiy,lox:hix, clr);
            tone=median(sub_area(:));
            split_im(loy:hiy,lox:hix, clr)=tone;
            sub_area_ticks=add_ticks(sub_area);
            overlay_im(loy:hiy,lox:hix, clr)=sub_area_ticks;
        end
        
    end
    
function sub_area_ticks=add_ticks(sub_area)
    %add markers
     sub_area_ticks=sub_area;
    [rr,cc]=size(sub_area_ticks);    
    tick_halfsize=ceil(rr/100);
    h_ticks_x=round(linspace(1,cc,5));
    v_ticks_y=round(linspace(1,rr,5));
    for i=2:4
        %bot/top
        sub_area_ticks(1:1+tick_halfsize,h_ticks_x(i)-tick_halfsize:h_ticks_x(i)+tick_halfsize)=...
            -sub_area_ticks(1:1+tick_halfsize,h_ticks_x(i)-tick_halfsize:h_ticks_x(i)+tick_halfsize);
        sub_area_ticks(rr-tick_halfsize:rr,h_ticks_x(i)-tick_halfsize:h_ticks_x(i)+tick_halfsize)=...
            -sub_area_ticks(rr-tick_halfsize:rr,h_ticks_x(i)-tick_halfsize:h_ticks_x(i)+tick_halfsize);
        %left/right
        sub_area_ticks(v_ticks_y(i)-tick_halfsize:v_ticks_y(i)+tick_halfsize,1:1+tick_halfsize)=...
            -sub_area_ticks(v_ticks_y(i)-tick_halfsize:v_ticks_y(i)+tick_halfsize,1:1+tick_halfsize);
        sub_area_ticks(v_ticks_y(i)-tick_halfsize:v_ticks_y(i)+tick_halfsize,cc-tick_halfsize:cc)=...
            -sub_area_ticks(v_ticks_y(i)-tick_halfsize:v_ticks_y(i)+tick_halfsize,cc-tick_halfsize:cc);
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

function [outdata,outheaders]=diagnose_areas(areas,GR, plotit)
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
        if plotit
            bar(binax',hist_gr', 'b'); hold on;
            bar(binax+0.2',hist_sq', 'r'); hold on;
            title('sizes');
            ylabel('counts');
            xlabel('<size>, in phi^-n')
            legend('GR', 'SQ');
        end
        %calculate sizes:
        %phi short axis long axis #squares #Grs
        %squares:
        outdata_sq(:,1)=-binax;
        outdata_sq(:,2)=floor(GR.phi.^-binax*GR.conversion_unit);     %short axis        
        outdata_sq(:,3)=floor(GR.phi.^-binax*GR.conversion_unit); %long axis
        outdata_sq(:,4)=hist_sq;
        outdata_sq(:,5)=0*LS_per_size;
        outdata_sq(:,6)=0*PO_per_size;
        
        %rectangles:
        outdata_gr(:,1)=-binax;
        outdata_gr(:,2)=floor(GR.phi.^-binax*GR.conversion_unit);     %short axis        
        outdata_gr(:,3)=floor(GR.phi.^-(binax-1)*GR.conversion_unit); %long axis
        outdata_gr(:,4)=0*hist_gr;        
        outdata_gr(:,5)=LS_per_size;
        outdata_gr(:,6)=PO_per_size;
        outdata=[outdata_sq ;outdata_gr];
        outheaders=[{'phis'},{'short axis'},{'long axis'},{'# squares'}, {'# landscape'}, {'# portrait'}];