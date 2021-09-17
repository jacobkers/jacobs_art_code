function outim= Build_CombiIm(annot, artim,targetheight, stripunits,extrainfo,initval)
    %build combined number%artwork
    if nargin < 2
    initval.numbersize=1*[40 90];
    artim=100+ones(80,800,3); 
    artim(:,:,1)=0;
    close all;
    stripunits=1;
    annot='Fig.4.18-Hfst.5 '; 
    targetheight=165;
    
    extrainfo.hasboxstory=1;
    extrainfo.wasitsold=1;
    extrainfo.truesize_cm=[30 255];
    extrainfo.technique='Oil/Acrylic';    
    extainfo.type={'A'};
    extrainfo.RGB=[195.95 175.72 166.31];
    extrainfo.maxwidth=5;  %in stripunits!
    
    end
    
    artim=Scale_it_cat(artim,10E6,targetheight);  %scale it   
    [rA,cA, ~]=size(artim); 
    %[labelim,~,~]=MakeNumberPicture(rA,cA,no,stripunits,'vertical','loadnumbers'); 
    [labelim,~,~]=MakeAnnotationPicture(targetheight,annot,stripunits,'vertical','writetext',initval,extrainfo); 
    labelim=Scale_it_cat(labelim,10E6,targetheight);  %scale it           
    [rL,cL,~]=size(labelim);
    label_width_in_stripunits=(cL/rL);
    w_lim=extrainfo.maxwidth-label_width_in_stripunits;  %spare max room in stripunits
    [artim,trueheightadapt_factor]=check_oversize(artim,w_lim,stripunits,extrainfo);  
    %adapt artimage if too long; factor possibly needed for scalebar
    [rA,cA, rgb2]=size(artim); %re-check
    outim=zeros(rL,cL+cA,rgb2);
    for jj=1:3  %color
        if rgb2==3 
            outim(:,:,jj)=[labelim(:,:,jj)  squeeze(artim(:,:,jj))];           
        else %BW
            outim(:,:,jj)=[labelim(:,:,jj)  squeeze(artim(:,:))];
            
        end    
     end

if nargin<4
    imshow(outim);
    shading flat, colormap bone; axis equal ; axis tight; pause(0.3);
end

function [artim,trueheightadapt_factor]=check_oversize(artim,w_lim,stripunits,extrainfo);  
%adapt if too long 
%wlim=max width in strip units
%height picture=stripunits
[hh,ww,dd]=size(artim);
ww_eff=stripunits*ww/hh;
hh_su=hh/ww*(w_lim-0.5); 
%the effective max height of the current picture in strip units
%0.5 is for a bit of margin for the random walk placement


if ww_eff>w_lim-0.5 %it will not fit at intended strip height   
    height2add=ceil((stripunits-hh_su)*hh);          
    top_h=ceil((height2add/2));
    bot_h=height2add-top_h;
    %padd it with white strips
    topstrip=zeros(top_h,ww,dd);
    botstrip=zeros(bot_h,ww,dd);
    for cLi=1:dd
        topstrip(:,:,cLi)=extrainfo.RGB(cLi);
        botstrip(:,:,cLi)=extrainfo.RGB(cLi);
    end   

    artim=[topstrip; artim; botstrip];
    [rr_stack, ~,~]=size(artim);
    trueheightadapt_factor=rr_stack/hh;
    artim=Scale_it_cat(artim,10E6,hh);  %scale it to original height
else artim=artim;
end
    