function Golden_ratio_cutter;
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

%Main Sequence-------------------------------------------------
%function Get ori_image
switch 1
    case 1
        initval.inpath='C:\Users\jkerssemakers\Dropbox\JK_Art_recent\Continuous\matlab_art\2024_Golden_Ratio_Cutter\';
        initval.FileName='2023_02_23 CUR Lagun Mercho_gr.jpg';  
        
end
initval.outpath=initval.inpath;
initval.minsize=50; %smaller areas will not be splitted
initval.maxarea=180000; %larger areas will be splitted
initval.maxaspectratio=10; %longer areas will be splitted
initval.blackline=1;
initval.required_stepgain=10;  %The higher, the cruder
initval.k1=1;   %relative weight of aspect ratio to brightness
initval.k2=5;   %relative weight of color to brightness

Get_Areas(initval);
disp('done');


function Get_Areas(initval)
	%-------------------------------------------------	
	close all; 	cd(initval.inpath);
    source=strcat(initval.inpath,initval.FileName);        
	im=imread(source); 
	figure; 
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
        figure;
        imagesc(split_im);
        titl=strcat('Split-', int2str(N) , ' Pictures Mapped');
        axis equal tight
        title(titl);
        imwrite(split_im,[titl, '.jpg']);


        % Plotmenu: collect clicked tresholds plus associated file numbers
        %-----------------------------------
        mapnumbers=[mapnumbers [N,initval.required_stepgain]'];
        figure;
        subplot(2,2,2); plot(mapnumbers(1,:),mapnumbers(2,:), '.', 'MarkerSize', 20); hold; 
        axis([0 1.2*max(mapnumbers(1,:)) 0 1.2*max(mapnumbers(2,:))]); title('How much pictures needed?');
        xlabel('number of mapped pictures'); ylabel('crudeness value, a.u.');
        dont_stop=3;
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
	to_do_list=[initval.required_stepgain+1 1,1,w,h]';       %[w0, h0, w, h, dcval, crudeness]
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
            outbuf=Split_it(sub_im,initval);            
                %output gives relative coordinates [crudeness w0 h0 w h
                %greyval]' of two rectangles
            %adjust to absolute coordinates:
            outbuf(2,:)=outbuf(2,:)+w1-1;               
            outbuf(3,:)=outbuf(3,:)+h1-1;  
            %cosmetics:
            if initval.blackline==1, 
                fr=1; 
            else
                fr=0; 
            end;
            %test if one should continue:  
            if (outbuf(1,1) < initval.required_stepgain) && (h0*w0<initval.maxarea)  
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
        if length(to_do_list)==0, changes=0;,end         %all sub_ims have passsed the treshold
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

%convert to grayscale
for i=1:d,  
    gr_im=gr_im+im(:,:,i); ,  
end ; 
gr_im=gr_im/d;  


splitprops=classic_split(gr_im,initval);
    

function [idx,dcleft,dcright,step_gain]=Split(line,initval);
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
        [g,idx]=min(Chisq);     
        step_gain=stp*sqrt(window);        %expected rel.step accuracy relative to background noise
        
    else
        idx=0; ,dcleft=0;,dcright=0;,step_gain=0;    %blocked split
    end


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
[idx,dcleft,dcright,step_gain]=Split(line,initval); 

switch is_landscape
    case 1    %landscape
        sq1=[step_gain      1      1     idx   hh   dcleft];
        sq2=[step_gain      idx+1  1     ww-idx hh   dcright]; 
        splitprops=[sq1' sq2'];
    case 0   %portrait
        sq1=[step_gain  1 1        ww   idx   dcleft];  %[crudeness w0 h0 w h greyval]
        sq2=[step_gain  1 idx+1    ww   hh-idx dcright]; 
        splitprops=[sq1' sq2'];
end
