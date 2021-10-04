function outim= Build_CombiIm(annot, artim,targetheight, stripunits,extrainfo,initval)
    %build combined number%artwork
    if nargin < 2
        
    extrainfo.truesize_cm=[30 55];
    initval.numbersize=1*[40 90];
    artim=100+ones(extrainfo.truesize_cm(1),extrainfo.truesize_cm(2),3); 
    artim(:,:,1)=0;
    close all;
    stripunits=1;
    annot='Fig.4.18-Hfst.5 '; 
    targetheight=300;
    
    extrainfo.hasboxstory=1;
    extrainfo.wasitsold=1;
    extrainfo.place='Rottum';
    extrainfo.technique='Oil/Acrylic';    
    extrainfo.type={'X'};
    extrainfo.RGB=[195.95 175.72 166.31];
    extrainfo.maxwidth=5;  %in stripunits!    
    end
    
    artim=Scale_it_cat(artim,10E6,targetheight);  %scale it 
    
    if strcmp(char(extrainfo.type),'X')
        edge_width=8;
        artim=add_borderline(artim,edge_width);       
    end
    
    [~,cA,~]=size(artim);
    %pre-check size taken by label image
    [~, rL,cL,~]=MakeAnnotationPicture(targetheight,cA,annot,stripunits,'vertical','calculate',initval,extrainfo);  
    %labelim=Scale_it_cat(labelim,10E6,targetheight);  %scale it           
    %[rL,cL,~]=size(labelim);
    label_width_in_stripunits=(cL/targetheight);
    w_lim=extrainfo.maxwidth-label_width_in_stripunits;  %spare max room in stripunits 
    
    %adapt artimage if too long; factor needed for scalebar
    [artim,trueheightadapt_factor]=adapt_oversize(artim,w_lim,stripunits,extrainfo);  
    [~,cA,~]=size(artim);
    extrainfo.trueheightadapt_factor=trueheightadapt_factor; 
    [labelim, ~,~,scalebar]=MakeAnnotationPicture(targetheight, cA,annot,stripunits,'vertical','writetext',initval,extrainfo); 
     
    %combine the label image, the art image and the scalebar
    [rL,cL, dL]=size(labelim); %re-check
    [rs,cs, ds]=size(scalebar); %re-check
    [rA,cA, rgb2]=size(artim); %re-check
    outim=zeros(rL,cL+cA,rgb2);
    for jj=1:3  %color
        if rgb2==3 
            outim(:,:,jj)=[labelim(:,:,jj)  squeeze(artim(:,:,jj))];    
        else %BW
            outim(:,:,jj)=[labelim(:,:,jj)  squeeze(artim(:,:))];
                   end    
    end
    [rout,cout, ~]=size(outim); %re-check
    
    %% add info
    isart=strcmp(char(extrainfo.type),{'A'});
    issize=extrainfo.truesize_cm(2)>20;
    isscaled=~isempty(scalebar);
    if isart&issize&isscaled
        stripheight=round(targetheight/stripunits); %in pixels
        %1) paste size_text
        pos_sizetext=[cL, rA];
        txt_fnt=round(min([2*rs 200]));
        true_size_str=[num2str(extrainfo.truesize_cm(1)), 'x'... 
                       num2str(extrainfo.truesize_cm(2))];
        outim = insertText(outim,pos_sizetext,...
                       true_size_str,...
            'FontSize',txt_fnt, 'BoxOpacity',0.0,...
            'AnchorPoint','LeftBottom', 'TextColor','blue');  
        
        
        %paste scalebar, if it fits
         %check that scalebar doe not exceed 0.9*imagelength
        shift=0.6*stripheight;  
        ypos=rL-2*rs+1;
        xpos_startbar=cL+shift;
        spaceforbar=floor(0.9*cout-xpos_startbar);
        if spaceforbar>=cs
             xpos_endbar=xpos_startbar+cs-1;
        else
            xpos_endbar=xpos_startbar+spaceforbar-1;
            scalebar=scalebar(:,1:spaceforbar,:);
        end
        
       
        
        outim(ypos:ypos-1+rs,xpos_startbar:xpos_endbar,:)=scalebar;
        
        %paste location-text if space allows
        txt_L=length(extrainfo.place);  %in letters
        txt_L_pts=0.7*txt_fnt*txt_L;  %estimate
        startpos_loc=cL+cs+1.1*shift;
        endpos_txt=startpos_loc+txt_L_pts;
        if endpos_txt<cout
            pos_place=[startpos_loc,rA];
            outim = insertText(outim,pos_place,...
                           extrainfo.place,...
                'FontSize',txt_fnt, 'BoxOpacity',0.0,...
                'AnchorPoint','LeftBottom', 'TextColor','blue');
        end
    end

if nargin<4
    imshow(outim);
    shading flat, colormap bone; axis equal ; axis tight; pause(0.3);
end
dum=1;

function [artim,trueheightadapt_factor]=adapt_oversize(artim,w_lim,stripunits,extrainfo);  
%adapt if too long 
%wlim=max width in strip units
%height picture=stripunits
trueheightadapt_factor=1;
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
    


function artim=add_borderline(artim,edge_width)
artim(1:edge_width,:,1)=255; %top
artim(end-edge_width+1:end,:,1)=255; %bot
artim(:,end-edge_width+1:end,1)=255; %right
artim(:,1:edge_width,1)=255; %left

artim(1:edge_width,:,2:3)=0; %top
artim(end-edge_width+1:end,:,2:3)=0; %bot
artim(:,end-edge_width+1:end,2:3)=0; %right
artim(:,1:edge_width,2:3)=0; %left
