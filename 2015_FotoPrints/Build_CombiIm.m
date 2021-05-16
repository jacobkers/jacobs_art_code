function outim= Build_CombiIm(no, artim,targetheight, stripunits,extrainfo,initval)
    %build combined number%artwork
    if nargin < 2
    artim=zeros(80,800,3); artim(:,:,3)=90;
    close all;
    stripunits=4;
    no=567; 
    targetheight=165;
    extrainfo.wasitsold=1;
    end
    
    artim=Scale_it_cat(artim,10E6,targetheight);  %scale it   
    [rA,cA, rgb2]=size(artim); 
    [labelim,~,~]=MakeNumberPicture(rA,cA,no,stripunits,'vertical','loadnumbers'); %dry run
    labelim=Scale_it_cat(labelim,10E6,targetheight);  %scale it           
    [rL,cL,~]=size(labelim);
    w_lim=extrainfo.maxwidth-cL;  %spare max room
    artim=check_oversize(artim,w_lim,targetheight);  %adapt if too long 
    
    outim=zeros(rL,cL+cA,rgb2);
    for jj=1:3  %color
        if rgb2==3 
            outim(:,:,jj)=[labelim  squeeze(artim(:,:,jj))];           
        else %BW
            outim(:,:,jj)=[labelim  squeeze(artim(:,:))];
            
        end
        if extrainfo.wasitsold  %add red dot
                [rL,cL,~]=size(labelim);
                outim(1:ceil(cL/2),ceil(cL*(1-1/2)):cL,2:3)=0;  
        end
     end

if nargin<4
    imshow(outim);
    shading flat, colormap bone; axis equal ; axis tight; pause(0.3);
end

function artim=check_oversize(artim,w_lim,targetheight);  
%adapt if too long 
[~,cc,dd]=size(artim);
if cc>w_lim-ceil(targetheight/2); %with a bit of margin  to make it fit  
    artim=Scale_it_cat(artim,w_lim-ceil(targetheight/2),10E6);  %scale it to max width
    [rr2,cc2,dd2]=size(artim);
    top_h=floor((targetheight-rr2)/2);
    bot_h=targetheight-toph;
    %padd it with white strips
    topstrip=zeros(top_h,cc2,dd2);
    botstrip=zeros(bot_h,cc2,dd2);
    for cLi=1:dd2
        topstrip(:,:,cLi)=extrainfo.RGB(cLi);
        botstrip(:,:,cLi)=extrainfo.RGB(cLi);
    end
    
    artim=[topstrip; artim; botstrip];
else artim=artim;
end
    