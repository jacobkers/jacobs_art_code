function PasteImage2Area
%-------------------------------------------
%This functions searches preselected images on the basis of a pre-made match-list
%input from MatchImage2Area:  rows[filcode_a filcode_b w0 h0 w h cR cG cB]
%Jacob Kerssemakers, 23 januari 2007.
%--------------------------------------------------




initval.inpath='D:\Jacob\Art\0_Website\Science_Illustration\Done';
%initval.inpath='D:\Jacob\Art\FlowersJacob\Resized';
initval.outpath=initval.inpath;
cd(initval.inpath);
PathName=initval.inpath;

names=dir('*.jpg');
store_images=0;
sh=0;                                           %shadow
if store_images==1
    rmdir('Done','s');
    mkdir('Done');
end
close all;

cnt=1;
%create a workplace that resembles the website--------------------------
	framey=ceil(520*1.3);
	framex=ceil(760*1.3);
    scr1='D:\Jacob\Art\0_Website\Admin\Background.jpg'; %empty
    Webscreen=imread(scr1); %zeros(520,760,3); %RGB 
	 
     
    scrsz = get(0,'ScreenSize');
	posx=ceil(scrsz(4)-framey)/2;
	posy=ceil(scrsz(3)-framex)/2;

    [FileName_ori,PathName,im_ori]=Get_file(initval);  %get original image (hand-loaded) 
    off_w=50;
    off_h=50; 
    [ho,wo,d]=size(im_ori);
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
                cd(PathName);
            end
end            
% 5 show the result, create names, write file
                 close all;
                figure
                imagesc(Webscreen);
                pause(1);
                title('Matched images');

    %close all;
    %disp(outname);
    %imwrite(outim, outname, 'jpg')
    cd(PathName);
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
