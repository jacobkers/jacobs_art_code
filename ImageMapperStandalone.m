function dum=ImageMapperStandalone;
%This program codes an image in other images, such that a mosaic of varying
%size is made. JacobKers2010
close all;

initval.crudeness=305;  %The higher, the cruder
initval.minsize=400; %smaller areas will not be splitted

switch 8
    case 1
        initval.inpath='D:\Jacob\Art_and_Frequent\200910Wackers\Wack0910_RobertVorstman\';
        initval.FileName='DSCF9657.jpg'; %oosterdok
    case 2
        initval.inpath='D:\Jacob\Art_and_Frequent\200910Wackers\Wack0910_Vrij_Chielvluggen\';
        initval.FileName='DSCF9447.jpg'; %tether
    case 3
        initval.inpath='D:\Jacob\Art_and_Frequent\200910Wackers\Wack0910_Vrij_Chielvluggen\';
        initval.FileName='DSCF9379.jpg'; %tether
   case 4
        initval.inpath='D:\jkerssemakers\My Documents\Art_and_Leisure\Art\2012 All Wackers\2012 WackExamen\ImageMapTryOuts\';
        initval.FileName='2011_Clicos Cut1.jpg'; %tether 
   case 5
        initval.inpath='C:\Users\jkerssemakers\Dropbox\JK Art_recent\2020_06_26 Katwijk KEPA\';
        initval.FileName='katwijk skyline_3.jpg';  
   case 6
        initval.inpath='C:\Users\jkerssemakers\Dropbox\JK Art_recent\2020_11_22 Zutphen Bolwerck\DNA_atelier\';
        initval.FileName='rietberg_aq.jpg'; %tether 
   case 7
        initval.inpath='C:\Users\jkerssemakers\Dropbox\JK Art_recent\2020_11_22 Zutphen Bolwerck\DNA_atelier\';
        initval.FileName='zuil2.jpg'; %tether    
        initval.crudeness=300;  %The higher, the cruder
        initval.minsize=270; %smaller areas will not be splitted
  case 8
        initval.inpath='C:\Users\jkerssemakers\Dropbox\JK Art_recent\2020_11_22 Zutphen Bolwerck\fotos_Zutphen\';
        initval.FileName='2020_09_08 Mijn Oog_b.jpg'; %tether    
        initval.crudeness=60;  %The higher, the cruder
        initval.minsize=150; %smaller areas will not be splitted
end


initval.maxarea=18E6; %larger areas will be splitted
initval.outpath=initval.inpath;
initval.maxaspectratio=20; %longer areas will be splitted
initval.blackline=3;
initval.onlylines=1;


initval.k1=1;   %relative weight of aspect ratio to brightness
initval.k2=5;   %relative weight of color to brightness
initval.modus='auto';
initval.precooked=1; %if directory is already analyzed (user input)
%props=Get_Props(initval);

if initval.precooked==0
    props=Get_Props(initval);
end
	dum=Get_Areas(initval);
   
%    dum=ginput(1); %wait user
    
	%matchlist=MatchImage2Area(initval);
	%dum=ginput(1)  %wait user
    %dum=PasteImage2Area(initval);

dum=1;

function matchlist=MatchImage2Area(initval) ;
	%-----------------------------------------------------
	%This function maps properties of a list of images to properties of a list
	%of areas. Properties to be matched are aspect ratio, brightness, color (RGB).
	%input1: image properties: as rows[filcode_a filcode_b w h  Av_red Av_gre Av_blu]
	%input2:area properties: rows[pos_w0 pos_h0 w h  Av_red Av_gre Av_blu]'
	%output:area-image matches rows[filcode_a filcode_b w0 h0 w h cR cG cB]
	%....with c a change factor to adapt the image slightly
	
	%note: areas from color image, for a start
	%Jacob Kerssemakers, 23-1-2007
	%-------------------------------------------------------------
	
	%settings
	k1=initval.k1;   %relative weight of aspect ratio to brightness
	k2=initval.k2;   %relative weight of color to brightness
	
	% get lists
	
	cd(initval.inpath); 
	%PathName=initval.inpath;
	areas=load('Areas.csv');                %rows[pos_w0 pos_h0 w h  Av_red Av_gre Av_blu]'
	images=load('ImageProps.csv');          %rows[filcode_a filcode_b w h  Av_red Av_gre Av_blu]
	la=length(areas); 	li=length(images);
	di_ai=zeros(li);                        %array to fill with distances
	matchlist=[];                          %[filcode_a filcode_b w0 h0 w h cR cG cB]
	
	for i=1:la
        msg=strcat('file ', int2str(i), ' from ',int2str(la));, disp(msg);
        GrA=mean(areas(i,5:7));             %brightness
        AsA=areas(i,4)/areas(i,3);          %aspect ratio, h/w
        ReA=areas(i,5);                     %Red
        GreA=areas(i,6);                    %Green
        BluA=areas(i,7);                    %Blue
         for j=1:li 
            Gri=mean(images(j,5:7));        %brightness
            Asi=images(j,4)/images(j,3);    %aspect ratio, h/w
            Rei=images(j,5);                %Red
            Grei=images(j,6);               %Green
            Blui=images(j,7);               %Blue
            %squared weighted distance image to area:      
            if (Grei==0 & Blui==0) %b/w image
                d_ai(j)=0*(01-Gri/GrA)^2 + k1*(1-Asi/AsA)^2 +k2*((1-Rei/ReA)^2 +(1-Grei/GreA)^2 + (1-Blui/BluA)^2);
            else
                d_ai(j)=0*(01-Gri/GrA)^2 + k1*(1-Asi/AsA)^2 +k2*((1-Rei/ReA)^2 +(1-Grei/GreA)^2 + (1-Blui/BluA)^2);
            end
        end
        [bestmatch,idx]=min(d_ai);          %Best (non-unique) image
        ch_w=areas(i,3)/images(idx,3);      %ratio of widths
        ch_w=areas(i,4)/images(idx,4);      %ratio of heights
        ch_Red=images(idx,5)/areas(i,5);    %ratio of Red   ' fit'
        ch_Gre=images(idx,6)/areas(i,6);    %ratio of Green
        ch_Blu=images(idx,7)/areas(i,7);    %Ratio of Blue
        
        
        matchlist=[matchlist [images(idx,1) images(idx,2) areas(i,1) areas(i,2) areas(i,3) areas(i,4) ch_Red ch_Gre ch_Blu]']; 
                            %[filcode_a filcode_b w0 h0 w h cR cG cB]
	end
	matchlist=matchlist';
	dlmwrite('Matchlist.txt',matchlist,'\t');
	csvwrite('Matchlist.csv',matchlist);



function dum=Get_Areas(initval)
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
	%back---a way to store giant archives of pictures?
	%Jacob Kerssemakers, started 18-1-2007 works 20-1 :-)
	
	%output: [pos_w0 pos_h0 w h  Av_red Av_gre Av_blu]'
	%------------------------------------------------------------
	
	%Main Sequence-------------------------------------------------
	%function Get ori_image
	%close all; 	cd(initval.inpath);
    source=strcat(initval.inpath,initval.FileName);        
	im=imread(source); 
	figure; 
    subplot(1,2,1); 
    imagesc(im);, title('Original image');
    axis equal tight
	im=double(im)+1;
	[h,w,d]=size(im);
	treshold_found=[]; 
	mapnumbers=[];
	dont_stop=1;
	cnt=0;
	
	%Main--------------------
	%treshold_estimate=Estimate_blocks(im); %Make an estimate of the treshold by autovariance of image-- 
	
    while dont_stop==1                     %try tresholds unitl happy     
        %figure; %subplot(2,2,2);
        [N_estimate,treshold_click, dont_stop]=Get_treshold(treshold_found,initval);
        if dont_stop==1
            [done_list,N]=Iterative_split(im,treshold_click,initval);      
            % Plotmenu: collect clicked tresholds plus associated file numbers
            %-----------------------------------
            if 0
            mapnumbers=[mapnumbers [N,treshold_click]'];
            subplot(2,2,2); plot(mapnumbers(1,:),mapnumbers(2,:), '.', 'MarkerSize', 20); hold; 
            axis([0 1.2*max(mapnumbers(1,:)) 0 1.2*max(mapnumbers(2,:))]); title('How much pictures needed?');
            xlabel('number of mapped pictures'); ylabel('crudeness value, a.u.');
            %----------------------------------------------------------------------
            end
            if initval.modus=='auto', dont_stop=3;end
        end
        if dont_stop==3 
            areas=Convert_Result(done_list,im); 
            dlmwrite('Areas.txt',areas','\t');       csvwrite('Areas.csv',areas');
            %matchlist=MatchImage2Area(initval);   %Find the best images 
        end
    end 
    saveas(gcf,[initval.inpath,initval.FileName(1:end-4), '_moz',num2str(N),'.jpg']);
	dum=1;
	%-----------------------------------------------------

 function [N_estimate,treshold_click, dont_stop]=Get_treshold(treshold_found,initval)
    %User_action: plot the number&treshold in the estimate_graph; 
	%subplot(2,2,2);
    m=initval.modus;
    switch m
        case 'man' 
        [N_estimate,treshold_click, dont_stop]=ginput(1); %user_input to set new treshold and repeat the iterative_split, or right-click to stop. 
        case 'auto'
        treshold_click=initval.crudeness;     N_estimate=150;     dont_stop=1; pause(1);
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
            h0=to_do_list(5,i)-1;         w0=to_do_list(4,i)-1;         w1=to_do_list(2,i);
            w2=to_do_list(2,i)+w0;        h1=to_do_list(3,i);           h2=to_do_list(3,i)+h0;
            
            sub_im=im(h1:h2,w1:w2,:);
            sub_im(sub_im<=0)=1;  %to separate lines
            if initval.blackline>0, fr=initval.blackline; else fr=0; end;   
            outbuf=Split_it(sub_im,initval);            %output gives relative coordinates
            outbuf(2,:)=outbuf(2,:)+w1-1;               %adjust to absolute coordinates : [crudeness w0 h0 w h greyval]
            outbuf(3,:)=outbuf(3,:)+h1-1;  
     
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
	temp_im=uint8(round(temp_im-1)); size(temp_im)
	subplot(1,2,2);
        imagesc(temp_im);
        axis equal tight
        title(strcat(int2str(N) , ' tiles'));
        if 0
    subplot(1,3,3);
    line_im=0*temp_im+255;
        lines=find(temp_im==0);
        line_im(lines)=1;
        imagesc(line_im);
        axis equal tight
        title('only lines');
%    dum=ginput(1) %wait user
        end
function props=Get_Props(initval);
	%this function checks image files in a directory, and collects properties
	%for later use
	%output: [filcode_a filcode_b w h  Av_red Av_gre Av_blu]'
	%Jacob 20-1-2007 ----------------------------------
		
	cd(initval.inpath);
	PathName=initval.inpath;
	names=dir('*.jpg');
	props=[];
	fils=length(names);
	for i=1:fils
		FileName=names(i).name;         %Get a file
		im=imread(FileName);
		im=double(im)+1;
		[h,w,d]=size(im);
        Av_red=mean(mean(im(:,:,1)));
        if d>1
            Av_gre=mean(mean(im(:,:,2)));
            Av_blu=mean(mean(im(:,:,3)));
        else
            Av_gre=0;
            Av_blu=0;
        end
        hue=mean([Av_red Av_gre Av_blu]');
        aspect=ceil(100*h/w);
        filarr=double(FileName);
        filcode_a=sum(filarr);
        filcode_b=length(filarr);
        props=[props [filcode_a filcode_b w h  Av_red Av_gre Av_blu]'];
        clear im;
        msg=strcat('imageprops:file ', int2str(i), ' from ',int2str(fils));, disp(msg);
	end 
        cd(initval.inpath);
        dlmwrite('ImageProps.txt',props','\t');
        csvwrite('ImageProps.csv',props');
        
function dum=PasteImage2Area(initval);
	%-------------------------------------------
	%This functions searches preselected images on the basis of a pre-made match-list
	%input from MatchImage2Area:  rows[filcode_a filcode_b w0 h0 w h cR cG cB]
	%Jacob Kerssemakers, 23 januari 2007.
	%--------------------------------------------------
	cd(initval.inpath);
	PathName=initval.inpath;
	
	names=dir('*.jpg'); 
	store_images=0;
	sh=0;                                           %shadow
	if store_images==1
        rmdir('Done','s');
        mkdir('Done');
	end
	%close all;
	
	cnt=1;
	%create a workplace that resembles the website--------------------------
	framey=ceil(520*1.3);
	framex=ceil(760*1.3);
    scr1='D:\Jacob\Art_and_Frequent\0_Website\Admin\Background.jpg'; %empty
    Webscreen=imread(scr1); %zeros(520,760,3); %RGB 
	 
     
    scrsz = get(0,'ScreenSize');
	posx=ceil(scrsz(4)-framey)/2; 		posy=ceil(scrsz(3)-framex)/2;
    cd(initval.inpath); im_ori=imread(initval.FileName);
    %[FileName_ori,PathName,im_ori]=Get_file(initval);  %get original image (hand-loaded) 
    
    off_w=50;         off_h=50;         [ho,wo,d]=size(im_ori);
    Webscreen(off_h+1:off_h+ho,off_w+1:off_w+wo,:)=im_ori;
        
	%Get the recipe to match the files
    matchlist=load('Matchlist.csv');
    matchlist=sort_on_key(matchlist,5)  %sort on col5 (size);
    lma=length(matchlist);
    filenames=zeros(length(names),2);
    for h=1:length(names)
        FileName=names(h).name;        %Get a filename     
        filarr=double(FileName);       %convert to code
        filenames(h,1)=sum(filarr);
        filenames(h,2)=length(filarr);
    end
        
    for i=1:lma
		%main --------------------------
        msg=strcat('file ', int2str(i), ' from ',int2str(lma));, disp(msg);        
        f=find((filenames(:,1)==matchlist(i,1)& filenames(:,2)==matchlist(i,2)));  %if match  found        
        FileName=names(f(1)).name ;        %Get the name
        im=imread(FileName);            %Get the image

            %---------------------------
        %4a rescale the final picture
        if store_images==1
            wdt=760;
            hgt=425;
			outim2=Scale_it(im,wdt,hgt); 
        end
		%4b rescale to fit in allowed space                 %under construction!!!!!
        w0=matchlist(i,3)+off_w;
        h0=matchlist(i,4)+off_h;
        ch_Red=matchlist(i,7);                          %not activated yet
        ch_Gre=matchlist(i,8);
        ch_Blu=matchlist(i,9);
        
        w=matchlist(i,5) ;                    %replace by w
        h=matchlist(i,6);                     %replace by h
        outim=Scale_it(im,w,h);
		%outim=Deform_it(im,w,h);                    
        %outim=Recolor_it(outim, ch_Re,ch_Gre,ch_Blu)    %to be made!!!!!!!!!!
	
        %5 place in screen
       
        [h,w,d]=size(outim);
        Webscreen(h0:h0+h-1+sh,w0:w0+w+sh-1,:)=0;
        if d==1
            for j=1:3,Webscreen(h0:h0+h-1,w0:w0+w-1,j)=outim(:,:);,end
        else
            for j=1:d,Webscreen(h0:h0+h-1,w0:w0+w-1,j)=outim(:,:,j);,end   
        end

	    if store_images==1
            hi=int2str(h-30);
            wi=int2str(w-30);
            ho=int2str(h0);
            wo=int2str(w0);
            ct=int2str(cnt);
            lf=length(FileName);
            outname=strcat(ct,'_',FileName(1:lf-4),'_TH_','wo',wo,'ho',ho,'w',wi,'h',hi,'.jpg');
            
            [h2,w2,d2]=size(outim2);
            hi2=int2str(h2-30);
            wi2=int2str(w2-30);
            outname2=strcat(ct,'_',FileName(1:lf-4),'_FN_','w',wi2,'h',hi2,'.jpg');
            disp(outname);
            cd('Done\')
            imwrite(outim, outname, 'jpg');
            imwrite(outim2, outname2, 'jpg');
            cnt=cnt+1; 
            cd(initval.outpath);
        end
	end            
% 5 show the result, create names, write file
    %close all;
    figure;     imagesc(Webscreen);     pause(1);
    title('Matched images');

    cd(initval.outpath);
 %6 at the end, save the picture showing how the page is going to look------------------------------------------
    str = date;
    c=clock;
    hr=int2str(c(4));
    mn=int2str(c(5));
    nam=strcat('0_WebScreen',str,'_',hr,mn,'.jpg');
    imwrite(Webscreen,nam);, 
    Result_im=Webscreen(off_h+1:off_h+ho,off_w+1:off_w+wo,:);
    nam2=strcat('0_Result_im',str,'_',hr,mn,'.jpg');
    imwrite(Result_im,nam2);
    %-------------------------------   
    
    dum=1;
    
function [FileName,PathName,im]=Get_file(initval) 
%This function allows to select an image file
    cd(initval.inpath);
	[FileName,PathName] = uigetfile('*.jpg','Select the directory and file');
	cd(PathName);
    im=imread(FileName);
    
    function splitprops=Split_it(im,initval)
%This function splits an image in stepfit fashion
%determine aspect ratio
%average along longest direction over RGB %note: this promotes compact
%shapes. split this segment via simple fit; store values; add rank value; 
%input: double image, greyscale
%output: coordinates of 2 new images, %[crudeness w0 h0 w h greyval]

%functional part--------------------
[h,w,d]=size(im);
gr_im=zeros(h,w);
for i=1:d,  gr_im=gr_im+im(:,:,i); ,  end ; im=gr_im/d;  %convert to grayscale

r=(w>h)*1;
switch r
    case 1, line=mean(gr_im);    %landscape
    case 0, line=mean(gr_im');   %portrait
end
[idx,dcleft,dcright,crudeness]=Split(line,initval); 

switch r
    case 1    %landscape
        sq1=[crudeness      1      1     idx   h   dcleft];
        sq2=[crudeness      idx+1  1     w-idx h   dcright]; 
        splitprops=[sq1' sq2'];
    case 0   %portrait
        sq1=[crudeness  1 1        w   idx   dcleft];  %[crudeness w0 h0 w h greyval]
        sq2=[crudeness  1 idx+1    w   h-idx dcright]; 
        splitprops=[sq1' sq2'];
end
 %----------------------------------------------

function [idx,dcleft,dcright,crudeness]=Split(line,initval);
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
        crudeness=stp*sqrt(window);        %expected rel.step accuracy relative to background noise
        
    else
        idx=0; ,dcleft=0;,dcright=0;,crudeness=0;    %blocked split
	end



    
    
    % function treshold_estimate=Estimate_blocks(im)
%     %This function makes a pre-estimate of the number of blocks needed to reach
%     %a certain accuracy. It does so by shifting the image along a third (9 images), a quarter (16),
%     %and a fifth (25) and one_tenth(100) and taking its autovariance.
%     %input: image
%     %output: treshold_estimate vs. number of sub_images
% %-------------------------------------------
% 	[h,w,d]=size(im);
% 	im=double(im)+1;
% 	gr_im=zeros(h,w);
%     
% 	for i=1:d,  gr_im=gr_im+im(:,:,i); ,  end 
% 	gr_im=gr_im/d;
%     treshold_estimate=[1 mean(std(gr_im))/2^0.5]';
%     for d=3:30
%         dif=(mean(mean((gr_im(1:ceil(h/d),1:ceil(w/d))-gr_im(h-ceil(h/d)+1:h,(w-ceil(w/d)+1:w)))).^2))^0.5;
%         treshold_estimate=[treshold_estimate [d^2 dif*d^0.5]'];
%     end
% 	treshold_estimate=treshold_estimate';
%     subplot(2,2,2);
%     plot(treshold_estimate(:,1),treshold_estimate(:,2), '-o');
%   	title('Estimate');
% 	xlabel('Number of sub-ims needed, upper limit');
% 	ylabel('treshold estimate dif*d^0.5');

