function GoldenRatio_2024

phi=(1+5^0.5)/2;
unit_size=290;  %translate to non-unitary size (such as mm A4)

max_depth=-6;   % power of phi, sets smallest square to split
max_areas=200;
sigmas=25;  %for treshold; lower is deeper iteration


close all;
cur_code=pwd; cd .. ; main_code_path=pwd; addpath([main_code_path '\tools']);
cd(cur_code);

%% collect imagery
switch 1
    case 1
        initval.inpath=swap_path('Dropbox\JK_Art_recent\Continuous\matlab_art\2024_Golden_Ratio_Cutter\input\');      
        initval.FileName='2023_07_02 Hooibalen Compositie.jpg';   
        initval.FileName='2023_12_16 Groot Vogelnest_sq.jpg'; 
        initval.FileName='LetterJee.jpg';
        %initval.FileName='2020_04_09 Zutphen Keucheniusstraat.jpg'; 
        %initval.FileName='2023_07_02 Hooibalen Compositie.jpg';
        
end
source=strcat(initval.inpath,initval.FileName);        
im0=imread(source); 
im=double(im0)+1;
gr_im=(mean(im,3));
noise_estimate=std(diff(gr_im(:)))/2^0.5;





treshold=sigmas*noise_estimate;
%% set up first elemant:
Areas(1)=Init_area;
Areas(1).xy_phi(:,1)=[0; 0];
Areas(1).w_h_phi=[0,0];
Areas(1).is_SQ=1;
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
        
        okay2split=check_split(area,gr_im,max_depth,treshold,phi);
        if okay2split
            if ~ area.is_SQ
                %try-run
                scorelist=[];
                for longcut=0:1
                    try_multiplet=Split_in_two(area,longcut); 
                    [score,~]=eval_multiplet(try_multiplet,gr_im,phi);
                    scorelist=[scorelist; [score, longcut]]; 
                end
                [~,worst_i]=max(scorelist(:,1));
                longcut=scorelist(worst_i,2);
                new_multiplet=Split_in_two(area,longcut); 
            else
                %try-run
                scorelist=[];
                for ax=1:2
                    for sh1=0:1
                        for sh2=0:1
                            try_multiplet=Split_in_three(area,[ax,sh1,sh2]);
                            [score,~]=eval_multiplet(try_multiplet,gr_im,phi);
                            scorelist=[scorelist; [score, ax,sh1,sh2]]; 
                        end
                    end
                end
                [~,worst_i]=max(scorelist(:,1));
                ax=scorelist(worst_i,2);
                sh1=scorelist(worst_i,3);
                sh2=scorelist(worst_i,4);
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
    if N_areas>=max_areas | N_new_areas==N_areas
        stop_it=1; 
    else
        Areas=new_Areas;
    end
end

%% calculate true sizes areas and show
figure(15);
subplot(2,2,1);
    imagesc(im0);
    title('original image');
    axis equal tight
subplot(2,2,2);
    plot(0,0); axis equal, hold on;
    [~,N_areas]=size(Areas);
    for ai=1:N_areas
        area=Areas(ai);
        [x_L,y_B,width,height]=translate_ID(phi, area);
        draw_rectangle(x_L,-y_B,width,-height);
    end
    title([num2str(N_areas) ' rectangles'])
subplot(2,2,3);
    split_im=build_split_image(im0,phi,Areas);
    imagesc(split_im);
    title('result');
    axis equal tight;
subplot(2,2,4);
    diagnose_areas(Areas);
    


function Areas_def=Init_area
%set up area list:
init_depth=10;  %maximum power of phi to consider (can expand)
Areas_def=struct('w_h_phi',[]);
Areas_def.xy_phi=NaN*zeros(2,init_depth); %sums of phi^-n; [.. + .. +..] etc
Areas_def.w_h_phi=[];
Areas_def.is_SQ=[];
Areas_def.is_landscape=[];

function [x0,y0,width,height]=translate_ID(phi,area);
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
    x0=x0+phi^x_phi(ii);
end
for ii=1:length(y_phi)
    y0=y0+phi^y_phi(ii);
end
width=phi^w_phi;
height=phi^h_phi;

function draw_rectangle(x_L,y_B,width,height);
x_R=x_L+width;
y_T=y_B+height;
Lw=0.2;
plot([x_L x_L],[y_B y_T], 'r-','LineWidth', Lw);
plot([x_L x_R],[y_T y_T], 'r-','LineWidth', Lw);
plot([x_R x_R],[y_B y_T], 'r-', 'LineWidth', Lw);
plot([x_R x_L],[y_B y_B], 'r-', 'LineWidth', Lw);

axis tight

function okay2split=check_split(area, gr_im,max_depth, treshold,phi);
    %check various limits
    depth=min(area.w_h_phi);
    too_deep=depth<=max_depth;
    
    [~,residu]=eval_multiplet(area,gr_im,phi);
    noisy=residu>treshold;
    okay2split=~too_deep & noisy;

function [score,residu]=eval_multiplet(areas,gr_im,phi);
[~,n_areas]=size(areas);
[rr,cc]=size(gr_im);
for ai=1:n_areas
    [x_L,y_B,width,height]=translate_ID(phi, areas(ai));
    lox=max([1 ceil(cc*x_L)]);
    hix=min([cc lox+floor(cc*width)]);
    loy=max([1 ceil(rr*y_B)]);
    hiy=min([rr loy+floor(rr*height)]);
    im_area=gr_im(loy:hiy,lox:hix);
    [rr1,cc1]=size(im_area);
    Area_i=(rr1*cc1);
    residu=std(im_area(:));
    subscore(ai)=residu.^2*(Area_i);     
end
score=(sum(subscore)/sum(Area_i)).^0.5;

function split_im=build_split_image(im0,phi,areas)
    split_im=0*im0;
    BL=2;  %blackline
    [~,n_areas]=size(areas);
    [rr,cc,dd]=size(im0);
    for ai=1:n_areas
        [x_L,y_B,width,height]=translate_ID(phi, areas(ai));
        lox=max([1 ceil(cc*x_L)]);
        hix=min([cc lox+floor(cc*width)]);
        loy=max([1 ceil(rr*y_B)]);
        hiy=min([rr loy+floor(rr*height)]);
        for clr=1:dd
            sub_area=im0(loy:hiy,lox:hix, clr);
            tone=mean(sub_area(:));
            split_im(loy+BL:hiy-BL,lox+BL:hix-BL, clr)=tone;
        end
    end
    
function [hist_short, hist_long, binax]=diagnose_areas(areas)
        binax=(0:12);
        [~,n_areas]=size(areas);
        for ai=1:n_areas
            shortaxes(ai)=min(-areas(ai).w_h_phi);
            longaxes(ai)=max(-areas(ai).w_h_phi);
        end
        hist_short=hist(shortaxes,binax);
        hist_long=hist(longaxes,binax);
        bar(binax',[hist_long' hist_short']);
        title('phi counts');
        legend('short axis', 'long axis');
     