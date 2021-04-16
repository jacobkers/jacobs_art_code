function Metsel
%Jacob Kerssemakers, 6 januari 2007.
%----------------------------------------------------------
%This program is a basis to try and test layouts of the website;
%it creates a workspace and allows the user to place and scale images on
%it. The sizes and positions can be stored to easily apply it to the real
%thing! Later, other patterns can be tried

%Uses: Get_points, Get_file, Scale_it
%---------------------------------------------------------

inclu_frame=1;  %make 0 to use without frames; reserves space for them;
close all;
workpad=path;
initval.inpath='D:\Jacob\Art\0_Website\';
cnt=1;
% 1) create a workplace that resembles the website
	framey=ceil(520*1.3);
	framex=ceil(760*1.3);
    %scr1='D:\Jacob\Art\0_Website\Admin\Background.jpg'; %empty
    scr1='D:\Jacob\Art\0_Website\Scapes\ScapesPortal.jpg' ; %used, pre-cooked in corel
	Webscreen=imread(scr1); %zeros(520,760,3); %RGB 
	scrsz = get(0,'ScreenSize')
	posx=ceil(scrsz(4)-framey)/2;
	posy=ceil(scrsz(3)-framex)/2;

    
but=1;   
while but ==1
%2 show and load an image of choice
	[FileName,PathName,im]=Get_file(initval);
    initval.inpath=PathName;
    initval.outpath=initval.inpath;
	close all;
    figure('Position',[0 0 100 100])
    imagesc(im);
%3 indicate  two  locations on the webscreen-picture, setting a maximum
%domain
	figure('Position',[posx posy framex framey])
	imagesc(Webscreen);
	points=ceil(Get_points(im,2));
    
%4a rescale the final picture
	initval.wdt=760;
	initval.hgt=425;
	outim2=Scale_it(im,initval.wdt,initval.hgt);   
%4b rescale to fit in allowed space
	initval.wdt=points(1,2)-points(1,1)-2*inclu_frame;
	initval.hgt=points(2,2)-points(2,1)-2*inclu_frame;
	outim=Scale_it(im,initval.wdt,initval.hgt); 

%5 place in screen
    h0=points(2,1)+inclu_frame;
    w0=points(1,1)+inclu_frame;
    [h,w,d]=size(outim);
    %for i=1:d
        if inclu_frame>0  %frame indication
            Webscreen(h0-inclu_frame:h0+h+2+inclu_frame,w0-inclu_frame:w0+w+2+inclu_frame,:)=0; %shadow
            Webscreen(h0-inclu_frame:h0+h-1+inclu_frame,w0-inclu_frame:w0+w-1+inclu_frame,1)=200;
            Webscreen(h0-inclu_frame:h0+h-1+inclu_frame,w0-inclu_frame:w0+w-1+inclu_frame,2)=200;
            Webscreen(h0-inclu_frame:h0+h-1+inclu_frame,w0-inclu_frame:w0+w-1+inclu_frame,3)=0;
        else
            Webscreen(h0+2:h0+h+2,w0+2:w0+w+2,:)=0; %shadow
        end
        Webscreen(h0:h0+h-1,w0:w0+w-1,:)=outim(:,:,:);
        
    %end
% show the result, write file
    hi=int2str(h-30);
    wi=int2str(w-30);
    ho=int2str(h0-10);  %small correction 
    wo=int2str(w0);
    ct=int2str(cnt);
    lf=length(FileName);
    outname=strcat(ct,'_',FileName(1:lf-4),'_TH_','wo',wo,'ho',ho,'w',wi,'h',hi,'.jpg');
    
    [h2,w2,d2]=size(outim2);
    hi2=int2str(h2-30);
    wi2=int2str(w2-30);
    outname2=strcat(ct,'_',FileName(1:lf-4),'_FN_','w',wi2,'h',hi2,'.jpg');
    
    disp(outname);
    
    figure('Position',[posx+100 posy+100 framex framey])
    imagesc(Webscreen);
    title('Click right to stop, left to continue');
    [xi,yi,but] = ginput(1);
    if but==1
        imwrite(outim, outname, 'jpg');
        imwrite(outim2, outname2, 'jpg');
        close all;
        cnt=cnt+1;
    else
        imwrite(outim, outname, 'jpg');
        imwrite(outim2, outname2, 'jpg');
        str = date;
        c=clock;
        hr=int2str(c(4));
        mn=int2str(c(5));
        nm=strcat('0_Example',str,'_',hr,mn,'.jpg');
        imwrite(Webscreen,nm);
        close all;
    end
    
end