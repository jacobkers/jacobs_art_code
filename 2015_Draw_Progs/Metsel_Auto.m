function Metsel_Auto
%Jacob Kerssemakers, 6 januari 2007.
%This program is a basis to create whole pages of the website;
%it creates a workspace and shows the user place and scale of images on
%it. %The sizes and positions can be stored to easily apply it to the real
%thing!
%later, other patterns can be tried
%Jacob, 7 januari 2007

workpad=path;
initval.inpath='D:\Jacob\_061221Home\Art\0_Website\Sketches\Boekjes\Batch\';
initval.outpath=initval.inpath;
use_images=0;

cd(initval.inpath);
PathName=initval.inpath;
names=dir;
rmdir('Done','s');
mkdir('Done');

close all;

cnt=1;% 1) create a workplace that resembles the website
	framey=ceil(520*1.3);
	framex=ceil(760*1.3);
    scr1='D:\Jacob\_061221Home\Art\0_Website\Admin\Background.jpg'; %empty
    Webscreen=imread(scr1); %zeros(520,760,3); %RGB 
	scrsz = get(0,'ScreenSize')
	posx=ceil(scrsz(4)-framey)/2;
	posy=ceil(scrsz(3)-framex)/2;


for i=4:length(names)
		%main --------------------------
            
            FileName=names(i).name;         %Get a file
            im=imread(FileName);
            %Action on file:create outfile 1, 2--------------------------------------
            %replace by automatic action that yields an upper right and lower left
            %position
                                        %points=ceil(Get_points(im,2));
                xpos=15*i;
                xsize=30+30*rand(1);
                ypos=450-1/250*(ceil(xpos/2))^2;
                ysize=20+20*rand(1);
                points=ceil([[xpos xpos+xsize];[ypos ypos+ysize]]);  %place in shifting square, with some variation
            %---------------------------
        %4a rescale the final picture
        if use_images==1
            initval.wdt=760;
            initval.hgt=425;
			outim2=Scale_it(im,initval); 
        end
		%4b rescale to fit in allowed space
			initval.wdt=points(1,2)-points(1,1);
			initval.hgt=points(2,2)-points(2,1);
			outim=Scale_it(im,initval); 
        
		%5 place in screen
            h0=points(2,1);
            w0=points(1,1);
            [h,w,d]=size(outim);
            %for i=1:d
            Webscreen(h0-1:h0+h+4,w0-1:w0+w+4,:)=0; %shadow
            if use_images==1
                Webscreen(h0:h0+h-1,w0:w0+w-1,:)=outim(:,:,:);
            else
                Webscreen(h0:h0+h-1,w0:w0+w-1,:)=255;
                
            end 
            %end
		% 5 show the result, create names, write file
            
            close all;
            figure('Position',[posx+100 posy+100 framex framey])
            imagesc(Webscreen);
            pause(1);
            title('Click right to stop, left to continue');
            if use_images==1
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
                cd(PathName);
            end 
    end 
    % 6 at the end, save the picture showing how the page is going to look------------------------------------------
    if use_images==1
        cd('Done');
        str = date;
        c=clock;
        hr=int2str(c(4));
        mn=int2str(c(5));
        nm=strcat('0_Example',str,'_',hr,mn,'.jpg');
        imwrite(Webscreen,nm);, 
    end 
    %close all;
    %disp(outname);
    %imwrite(outim, outname, 'jpg')
    cd(PathName);
end 
    %-------------------------------   
