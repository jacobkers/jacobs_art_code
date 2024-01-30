function Golden_ratio_cutter
%This program codes an image in other images, such that a mosaic of varying
%size is made. JacobKers2010
%This program will split an image in succesive rectangles
%A rectangles is split horizontally or vertically, via a stepfit on its column
%or row values respectively. This is essentially analogous to a one-D
%stepfit on a position-time track	
% The user input is the 'crudeness' of rectangles to be made.

%started 18-1-2007 
%works 20-1 :-)
%2024 edits: try a splitter that iteratively cuts following golden ratio
%this will standardize pieces in gr-rectangles and squares of discrete
%sizes
%Jacob Kerssemakers 

%output: [pos_w0 pos_h0 w h  Av_red Av_gre Av_blu]'
%------------------------------------------------------------
close all
%Main Sequence-------------------------------------------------
%function Get ori_image
switch 1
    case 1
        initval.inpath='C:\Users\jkerssemakers\Dropbox\JK_Art_recent\Continuous\matlab_art\2024_Golden_Ratio_Cutter\';
        initval.FileName='2023_02_23 CUR Lagun Mercho_gr.jpg'; 
        initval.FileName='2023_07_02 Hooibalen Compositie.jpg';
        %initval.FileName='2023_12_16 Groot Vogelnest_sq.jpg';
        %initval.FileName='Jacob.jpg';
        
end
initval.outpath=initval.inpath;
initval.split_style='classic';
initval.split_style='golden_ratio';
initval.minsize=100; %smaller areas will not be splitted
initval.maxarea=180000; %larger areas will be splitted
initval.maxaspectratio=10; %longer areas will be splitted
initval.blackline=0;
initval.required_stepgain_meas=10;  %The higher, the cruder
initval.k1=1;   %relative weight of aspect ratio to brightness
initval.k2=5;   %relative weight of color to brightness

Get_Areas(initval);
disp('done');





function Get_Areas(initval)
	%-------------------------------------------------	
	close all; 	cd(initval.inpath);
    source=strcat(initval.inpath,initval.FileName);        
	im=imread(source); 
	figure(2); 
    %subplot(2,2,1); 
    imagesc(im);
    title('Original image');
    axis equal tight
	im=double(im)+1;
	[h,w,d]=size(im);
	treshold_found=[]; 
	mapnumbers=[];
	dont_stop=1;
	cnt=0;
	
	%Main--------------------	   
    if dont_stop==1
        [done_list,N, split_im]=Iterative_split(im,initval); 
        figure(3);
        imagesc(split_im);
        titl=strcat('Split-', int2str(N) , ' Pictures Mapped');
        axis equal tight
        title(titl);
        imwrite(split_im,[titl, '.jpg']);

        % Plotmenu: collect clicked tresholds plus associated file numbers
        %-----------------------------------
        if 0
            mapnumbers=[mapnumbers [N,initval.required_stepgain]'];
            figure(1);
            subplot(2,2,2); plot(mapnumbers(1,:),mapnumbers(2,:), '.', 'MarkerSize', 20); hold; 
            axis([0 1.2*max(mapnumbers(1,:)) 0 1.2*max(mapnumbers(2,:))]); title('How much pictures needed?');
            xlabel('number of mapped pictures'); ylabel('crudeness value, a.u.');
            dont_stop=3;
        end
    end
    if dont_stop==3 
        areas=Convert_Result(done_list,im); 
        dlmwrite('Areas.txt',areas','\t');       
        csvwrite('Areas.csv',areas');
    end	
    
 function areas=Convert_Result(done_list,im);
%input:im,  done_list[, crudeness w0, h0, w, h, dcval]
%output: [pos_w0 pos_h0 w h  Av_red Av_gre Av_blu]'
 ld=length(done_list(1,:));
 areas=[];
 for i=1:ld
      h0=done_list(5,i)-1;
      w0=done_list(4,i)-1;
      w1=done_list(2,i);
      w2=done_list(2,i)+w0;
      h1=done_list(3,i);
      h2=done_list(3,i)+h0;
      sub_im=im(h1:h2,w1:w2,:); 
      Av_red=mean(mean(sub_im(:,:,1)));
      Av_gre=mean(mean(sub_im(:,:,2)));
      Av_blu=mean(mean(sub_im(:,:,3)));
      areas=[areas [w1 h1 done_list(4,i) done_list(5,i)  Av_red Av_gre Av_blu]'];
  end


function [done_list,N, split_im]=Iterative_split(im,initval);
	%work through the to_split_list until it is empty.
        %pick an unflagged sub_im from to_split_list
        %split the sub_im (Split_it); store the crudeness_ratio
        %check if the treshold is passed. If so:
            %remove the old sub_im from the to_do_list
            %add the new sub_ims to the 'done-list
	%output: a collection of squares that covers the whole image(!);  a number of images found for this treshold 
	
	[h,w,d]=size(im);
	temp_im=0*im;
	to_do_list=[initval.required_stepgain_meas+1 1,1,w,h, initval.required_stepgain_meas+1]';       %[w0, h0, w, h, dcval, crudeness]
	done_list=[];
	to_do_list_nw=[];
	changes=1;
	while changes==1
    %walk all areas and check if these need to be split.
    %the new list of areas to gets longer if an area is split. 
        li=length(to_do_list(1,:));
        for rect_i=1:li
            %pick a rectangle:
            w0=to_do_list(4,rect_i)-1;
            h0=to_do_list(5,rect_i)-1;                              
            w1=to_do_list(2,rect_i);
            w2=to_do_list(2,rect_i)+w0;        
            h1=to_do_list(3,rect_i);           
            h2=to_do_list(3,rect_i)+h0;
            sub_im=im(h1:h2,w1:w2,:);
            %convert to grayscale                      
            sub_im_gr=sum(sub_im,3)/d; 
            switch initval.split_style
                case 'classic',
                    outbuf=classic_split(sub_im_gr,initval); 
                case 'golden_ratio',
                    outbuf=goldenratio_split(sub_im_gr,initval);
            end
            %output gives relative coordinates [crudeness w0 h0 w h
                %greyval]' of two or three rectangles
            %adjust to absolute coordinates:
            outbuf(2,:)=outbuf(2,:)+w1-1;               
            outbuf(3,:)=outbuf(3,:)+h1-1;  
            %cosmetics:
            if initval.blackline==1, 
                fr=2; 
            else
                fr=0; 
            end;
            %test if one should continue:            
            is_good=(outbuf(7,1) < initval.required_stepgain_meas);            
            if  is_good && (h0*w0<initval.maxarea)  
                %transfer unsplit-area to 'done':
                 done_list=[done_list (to_do_list(:,rect_i))]; 
                 %adapt picture: 
                 for j=1:d 
                    temp_im(h1+1+fr:h2-fr,w1+fr:w2-fr,j)=mean(mean(sub_im(:,:,j))); 
                 end
             else                                    %correct split, addit
                 to_do_list_nw=[to_do_list_nw outbuf];   %take the new ones as 'to do'
            end     
        end
        to_do_list=to_do_list_nw;
        to_do_list_nw=[];
        if isempty(to_do_list), 
            changes=0;
        end         %all sub_ims have passsed the treshold
	end
	N=length(done_list);
	split_im=uint8(round(temp_im-1)); size(temp_im);
    
function splitprops=Split_it(im,initval)
%This function splits an image in stepfit fashion
%determine aspect ratio
%average along longest direction over RGB %note: this promotes compact
%shapes. split this segment via simple fit; store values; add rank value; 
%input: double image, greyscale
%output: coordinates of 2 new images, %[crudeness w0 h0 w h greyval]
[h,w,d]=size(im);
gr_im=zeros(h,w);


    



function splitprops=classic_split(gr_im,initval);
% the following is the classic simple split: 
% always split on the longest axis
% find the best split, 

[hh,ww]=size(gr_im);
is_landscape=(ww>hh)*1;
switch is_landscape
    case 1, line=mean(gr_im);    %landscape
    case 0, line=mean(gr_im');   %portrait
end
[idx,dcleft,dcright,step_gain, step_gain_meas]=Split(line,initval,0); 

switch is_landscape
    case 1    %landscape
        sq1=[step_gain     1      1     idx   hh   dcleft step_gain_meas];
        sq2=[step_gain     idx+1  1     ww-idx hh   dcright step_gain_meas]; 
        splitprops=[sq1' sq2'];
    case 0   %portrait
        sq1=[step_gain  1 1        ww   idx   dcleft step_gain_meas];  %[crudeness w0 h0 w h greyval]
        sq2=[step_gain  1 idx+1    ww   hh-idx dcright step_gain_meas]; 
        splitprops=[sq1' sq2'];
end

function splitprops=goldenratio_split(gr_im,initval);
% the following is the classic simple split: 
% always split on the longest axis
% find the best split, 


splitprops=get_best_GR_cut(gr_im, initval);
    %splitprops=get_best_SQ_cut(gr_im, initval);

function splitprops=get_best_GR_cut(gr_im, initval);
    %split a square in 3 areas (8 possibilities);
    %split a rectangle in 2 (two possibilities)
    %check if it a square (SQ) or a golden Ratio Rectangle (GR).
    phi=(1+5^0.5)/2;
    margin=0.1;
    [rr,cc]=size(gr_im);
    longax=max([rr cc]);
    shortax=min([rr cc]);
    %check shape:
    if longax/shortax<(1+margin) 
       shape='square';
    else
       shape='rectangle';
    end
    %GR: get a square and a rectangle
    %SQ: get two rectangles and a square
    
    South_North_line=mean(gr_im');
    West_East_line=mean(gr_im)';
    
    [rr,cc]=size(gr_im);
    is_landscape=(cc>rr)*1;            
    if is_landscape
       line=West_East_line;    %landscape
    else 
        line=South_North_line;   %portrait
     end
    LW=length(line);
    short_idx=round(LW/(phi^2));
    long_idx=round(LW/phi); 
    cut_pair=[short_idx long_idx];
    %build rectangle list---------------------------
    sub_area_list=[];
    zo'n lijst moet aangeven:
    rect: 
      if landscape:
        hor-shrt (new_sq East)
        hor-long (new_sq West)
      if portrait
         ver_shrt (new_sq North)
         ver_long (new_sq_South)
    qu: 
        hor shrt-shrt (vert_rect, nw_sq in SouthWest)
        hor-shrt-long (vert_rect, nw_sq in NorthWest)
        hor-long-shrt (vert_rect, nw_sq in NorthEast
        hor-long-shrt (vert_rect, nw_sq in SouthEast)
        ver shrt-shrt (hor_rect, nw_sq in SouthEast)
        ver-shrt-long (hor_rect, nw_sq in SouthWest)
        ver-long-shrt (hor_rect, nw_sq in NorthWest)
        ver-long-shrt (hor_rect, nw_sq in NortEast))
        
    
    
    
    for ii=1:2 %horizontal/vertical
        if 
        for jj=1:2 %long_short 1 side
        cut1=cut_pair(jj);
        if square
            pick smallest area, split on long axis
            for kk=1:2
                cut2=cut_pair(jj);
            end
        end
     end
    replace by follwing: for all rectangles (within the loop)
    %try two splits, along the long direction of the rectangle:
    [idx1,dcleft1,dcright1,step_gain1, step_gain_meas1]=Split(line,initval,long_idx);    
    [idx2,dcleft2,dcright2,step_gain2, step_gain_meas2]=Split(line,initval,short_idx); 
    fit_score1=cc*rr*step_gain_meas1;
    fit_score2=cc*rr*step_gain_meas2;
    
    candidates=[[idx1,dcleft1,dcright1,step_gain1, step_gain_meas1] ;
                [idx2,dcleft2,dcright2,step_gain2, step_gain_meas2]];
    %pick the best one (based on which single-split ChisQ is lowest)
    [~, bi]=min([step_gain_meas1 step_gain_meas2]);
    idx=candidates(bi,1);
    dcleft=candidates(bi,2);
    dcright=candidates(bi,3);
    step_gain=candidates(bi,4);
    step_gain_meas=candidates(bi,5);
    
%build the list of new squares
switch is_landscape
    case 1    %landscape
        sq1=[step_gain     1      1     idx   rr   dcleft step_gain_meas];
        sq2=[step_gain     idx+1  1     cc-idx rr   dcright step_gain_meas]; 
        splitprops=[sq1' sq2'];
    case 0   %portrait
        sq1=[step_gain  1 1  cc   idx   dcleft step_gain_meas]; 
        sq2=[step_gain  1 idx+1  cc   rr-idx dcright step_gain_meas]; 
        splitprops=[sq1' sq2'];
end

function [chosen_idx,chosen_dcleft,chosen_dcright,step_gain, step_gain_meas]=Split(line,initval,forced_idx);
	%this function adresses a one-dim array 'rij'and determines the best step-fit there
    %As the aim is to map pictures, only a split in the middle part is
    %allowed
	window=length(line);
    if window>initval.minsize
        lowlim=ceil(window/4);
        Chisq=(1:window-1)*0;
        for t=lowlim:window-lowlim;
            left=line(1:t);
            right=line(t+1:window);
            dcleft=mean(left);
            dcright=mean(right);
            stp=abs(dcright-dcleft);
            Chisq(t)=(sum((left-dcleft).^2)+sum((right-dcright).^2))/(window-1);
        end
        Chisq(1:lowlim-1)=Chisq(lowlim)+1;                      %padding
        Chisq(window-lowlim:window-1)=Chisq(window-1-lowlim)+1;
        if forced_idx==0
            [chosen_Chisq,chosen_idx]=min(Chisq);     
        else
            chosen_idx=forced_idx;
            chosen_Chisq=Chisq(chosen_idx);                       
        end
        chosen_dcleft=mean(line(1:chosen_idx));
        chosen_dcright=mean(line(chosen_idx+1:end));

        step_gain=stp*sqrt(window);        %expected rel.step accuracy relative to background noise
        step_gain_meas=nanmax(Chisq)-chosen_Chisq;  %same, measured residu gain
    else
        chosen_idx=0; 
        chosen_dcleft=0; 
        chosen_dcright=0;
        step_gain=0; 
        step_gain_meas=0;   %blocked split
    end