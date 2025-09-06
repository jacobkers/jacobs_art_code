function outdata=Get_Areas(im)
%-------------------------------------------------
%This program will split an image in succesive rectangles
%A rectangles is split horizontally or vertically, via a stepfit on its column
%or row values respectively. This is essentially analogous to a one-D
%stepfit on a position-time track

% The user input is the 'crudeness' of rectangles to be made.
% later, the set of squares can be fitted with other images, via aspect ratio,
% average value etc. 

% note for later: might adapt treshold to brightness of result to refine lighter parts
% note: might drop darkest list to create smooth background
% for later, webgame: 'pixel-fight' where people can conquer pixel space
% note: it is easy to add a manual split by clicking in the picture; to
% refine certain parts!
%there is some loop here: the resulting pictures themselves can be fed
%back---a way to store giant archives of picutures?
%Jacob Kerssemakers, started 18-1-2007 works 20-1 :-)

%output: [pos_w0 pos_h0 w h  Av_red Av_gre Av_blu]'
%------------------------------------------------------------

%Main Sequence-------------------------------------------------
%function Get ori_image
close all;
initval.minsize=20; %smaller areas will not be splitted
initval.maxarea=10000; %larger areas will be splitted
initval.maxaspectratio=3; %longer areas will be splitted
%initval.inpath='C:\Matlab6p5\work';
initval.inpath='D:\Jacob\Art\0_Website\Science_Illustration\Done';
%initval.inpath='D:\Jacob\Art\FlowersJacob\Resized';
cd(initval.inpath);
PathName=initval.inpath;
%initval.inpath='D:\Jacob\_061221Home\Art\';, initval.outpath=initval.inpath;
[FileName,PathName,im]=Get_file(initval);
%FileName='oog2.jpg'
                                    %'1999_roodhand.jpg'
                                    %'Demeisjes1.jpg';
                                    %'2003_z12_grootgrafiek_b.jpg'; 
%[FileName,PathName,im]=Get_file(initval);
            
im=imread(FileName); 
figure; subplot(2,2,1);, imagesc(im);, title('Original image');
im=double(im)+1;
[h,w,d]=size(im);
treshold_found=[]; 
mapnumbers=[];
dont_stop=1;
cnt=0;



%Main--------------------
treshold_estimate=Estimate_blocks(im); %Make an estimate of the treshold by autovariance of image-- 
while dont_stop==1                     %try tresholds unitl happy     
    subplot(2,2,2);
    [N_estimate,treshold_click, dont_stop]=Get_treshold(treshold_estimate, treshold_found);
    if dont_stop==1
        [done_list,N]=Iterative_split(im,treshold_click,initval);      
        % Plotmenu: collect clicked tresholds plus associated file numbers
        %-----------------------------------
        mapnumbers=[mapnumbers [N,treshold_click]'];
        subplot(2,2,2); plot(mapnumbers(1,:),mapnumbers(2,:), '.', 'MarkerSize', 20); hold; 
        axis([0 1.2*max(mapnumbers(1,:)) 0 1.2*max(mapnumbers(2,:))]); title('How much pictures needed?');
        xlabel('number of mapped pictures'); ylabel('crudeness value, a.u.');
        %----------------------------------------------------------------------
    end
    if dont_stop==3 
        areas=Convert_Result(done_list,im); 
        dlmwrite('Areas.txt',areas','\t');
        csvwrite('Areas.csv',areas');
        matchlist=MatchImage2Area(initval);   %Find the best images 
    end
end 

%-----------------------------------------------------

 function areas=Convert_Result(done_list,im);
%input:im,  done_list[, crudeness w0, h0, w, h, dcval]
%output: [pos_w0 pos_h0 w h  Av_red Av_gre Av_blu]'
 ld=length(done_list(1,:));
 areas=[];
 done_list'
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


function [done_list,N]=Iterative_split(im,treshold,initval);
%work through the to_split_list until it is empty.
    %pick an unflagged sub_im from to_split_list
    %split the sub_im (Split_it); store the crudeness_ratio
    %check if the treshold is passed. If so:
        %remove the old sub_im from the to_do_list
        %add the new sub_ims to the 'done-list
%output: a collection of squares that covers the whole image(!);  a number of images found for this treshold 

[h,w,d]=size(im);
temp_im=0*im;
to_do_list=[treshold+1 1,1,w,h]';       %[w0, h0, w, h, dcval, crudeness]
done_list=[];
to_do_list_nw=[];
changes=1;
while changes==1
    li=length(to_do_list(1,:));
    for i=1:li
        h0=to_do_list(5,i)-1;
        w0=to_do_list(4,i)-1;
        w1=to_do_list(2,i);
        w2=to_do_list(2,i)+w0;
        h1=to_do_list(3,i);
        h2=to_do_list(3,i)+h0;
        
        sub_im=im(h1:h2,w1:w2,:);
        fr=1;   
        outbuf=Split_it(sub_im,initval);            %output gives relative coordinates
        outbuf(2,:)=outbuf(2,:)+w1-1;               %adjust to absolute coordinates : [crudeness w0 h0 w h greyval]
        outbuf(3,:)=outbuf(3,:)+h1-1;  

        
        %if (outbuf(1,1) < treshold) & (h0*w0<initval.maxarea)   
                                                    %large&rough are splitted
         %    if outbuf(1,1)==0                      %blocked split, take the old one
                %done_list=[done_list (to_do_list(:,i))];
                %  else                                    %correct split, addit
                %done_list=[done_list outbuf];
                %end
                %else
            %to_do_list_nw=[to_do_list_nw outbuf];
          %end    
        
         if (outbuf(1,1) < treshold) & (h0*w0<initval.maxarea)   %one might stop  
                done_list=[done_list (to_do_list(:,i))];  %take the last one as 'done'
                for j=1:d 
                       temp_im(h1+1+fr:h2-fr,w1+fr:w2-fr,j)=mean(mean(sub_im(:,:,j))); %show it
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
temp_im=uint8(round(temp_im-1));
size(temp_im)
subplot(2,2,3),; imagesc(temp_im);
dum=1;
titl=strcat(int2str(N) , ' Pictures Mapped');
Title(titl);


%function im2_props=Split_it(im)  %Externally
%This function splits an image in stepfit fashion
%input: image, based on coordinats from an existing list
% output: two new coordinates; to be added to that list


function treshold_estimate=Estimate_blocks(im)
    %This function makes a pre-estimate of the number of blocks needed to reach
    %a certain accuracy. It does so by shifting the image along a third (9 images), a quarter (16),
    %and a fifth (25) and one_tenth(100) and taking its autovariance.
    %input: image
    %output: treshold_estimate vs. number of sub_images
%-------------------------------------------
	[h,w,d]=size(im);
	im=double(im)+1;
	gr_im=zeros(h,w);
    
	for i=1:d,  gr_im=gr_im+im(:,:,i); ,  end 
	gr_im=gr_im/d;
    treshold_estimate=[1 mean(std(gr_im))/2^0.5]';
    for d=3:30
        dif=(mean(mean((gr_im(1:ceil(h/d),1:ceil(w/d))-gr_im(h-ceil(h/d)+1:h,(w-ceil(w/d)+1:w)))).^2))^0.5;
        treshold_estimate=[treshold_estimate [d^2 dif*d^0.5]'];
    end
	treshold_estimate=treshold_estimate';
    subplot(2,2,2);
    plot(treshold_estimate(:,1),treshold_estimate(:,2), '-o');
  	title('Estimate');
	xlabel('Number of sub-ims needed, upper limit');
	ylabel('treshold estimate dif*d^0.5');
    
function [N_estimate,treshold_click, dont_stop]=Get_treshold(treshold_estimate, treshold_found)
    %User_action: plot the number&treshold in the estimate_graph; 
	subplot(2,2,2);
    [N_estimate,treshold_click, dont_stop]=ginput(1); %user_input to set new treshold and repeat the iterative_split, or right-click to stop.    
    