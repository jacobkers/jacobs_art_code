% please generate python code that is based on 'build_combi_im'
% The scalebar option is not used. It may be (much) simplified if possible, for example using direct inputs instead of the 'initval' prefix. 
% I'd like to have some switches so I can show labels, text etc or not. I'd like to keep the nargin option.
%It can use pre-transcribed functionality
% matlab code follows:

function outim= Build_CombiIm(annot, load_im, pixperlane,ww_canvas_lns, DB_props_thisim,IM_field_thisim,IM_props_thisim,initval)
    %build combined number%artwork

    if nargin < 2
        DB_props_thisim.FileNames='Test Image.jpg';
        DB_props_thisim.Height=30;
        DB_props_thisim.Length=255;
        initval.numbersize=1*[40 90];
        initval.usefilenamesinprint=1;
        initval.add_scalebar=0;
        load_im=100+ones(DB_props_thisim.Height,DB_props_thisim.Length,3); 
        load_im(:,:,1)=0;
        close all;
        annot='Fig.1.1-H2.1'; 
        pixperlane=300;
        
        IM_props_thisim.hasboxstory={1};
        DB_props_thisim.Sold=1;
        DB_props_thisim.Place='Den Haag';
        DB_props_thisim.Technique='Oil/Acrylic'; 
        DB_props_thisim.Lanes_to_cover=1;
        IM_props_thisim.types={'A'};
        IM_props_thisim.Red=195.95;
        IM_props_thisim.Green=175.72;
        IM_props_thisim.Blue=166.31;
        ww_canvas_lns=16.6;  %in stripunits! 
        
        IM_field_thisim.aspectratios= 1.3971
        IM_field_thisim.context_colors_B= 255
        IM_field_thisim.context_colors_G= 210
        IM_field_thisim.context_colors_R= 190
        IM_field_thisim.context_section= {'Bijvangst'}
        IM_field_thisim.heights= 1161
        IM_field_thisim.heights_annot= 370
        IM_field_thisim.heights_annot_norm= 0.95607
        IM_field_thisim.heights_art= 1111
        IM_field_thisim.heights_art_norm= 2.8708
        IM_field_thisim.heights_framestrip= 25
        IM_field_thisim.heights_framestrip_norm= 0.064599
        IM_field_thisim.widths= 1622
        IM_field_thisim.widths_annot= 22
        IM_field_thisim.widths_annot_norm= 0.056848
        IM_field_thisim.widths_art= 1600
        IM_field_thisim.widths_art_norm= 4.1344
        IM_field_thisim.widths_norm= 4.1912
    end 
    
    %add info to build graphics label
    extrainfo.type=IM_props_thisim.types;
    extrainfo.wasitsold=(strcmp(char(DB_props_thisim.Sold),'y'));               
    extrainfo.maxwidth=floor(ww_canvas_lns);  %in strip height units
    extrainfo.RGB=[IM_props_thisim.Red IM_props_thisim.Green IM_props_thisim.Blue];
    extrainfo.hasboxstory=IM_props_thisim.hasboxstory{1};
    extrainfo.truesize_cm=[DB_props_thisim.Height DB_props_thisim.Length];
    extrainfo.technique=char(DB_props_thisim.Technique);
    extrainfo.place=DB_props_thisim.Place;
    stripunits=DB_props_thisim.Lanes_to_cover;        
    [hh_im,ww_im,dd]=size(load_im);
    artim=Scale_it_cat(load_im,10E6,stripunits*pixperlane);  %scale it to final size       
    
    %% some type-specific actions
    if strcmp(char(extrainfo.type),'X')
        borderRGB=[0 0 255 ];  %blue box
        artim=add_borderline(artim, borderRGB,4);       
    end  
    if  0&strcmp(char(extrainfo.type),'A')
        borderRGB=[0 0 0 ];  %black
        artim=add_borderline(artim, borderRGB, 1);       
    end 
    if  0 && extrainfo.hasboxstory
        borderRGB=[255 0 0 ];  %red box
        artim=add_borderline(artim, borderRGB,4);       
    end 
    if strcmp(char(extrainfo.type),'D')
        [~,~,rgb2]=size(artim); 
        if rgb2==3, artim = rgb2gray(artim); end
    end
    
    w_lim=extrainfo.maxwidth-IM_field_thisim.widths_annot_norm;  %spare max room in stripunits     
    %adapt artimage if too long; factor is needed for scalebar
    [artim,trueheightadapt_factor]=adapt_oversize(artim,w_lim,stripunits,extrainfo);  
    [~,cA,~]=size(artim);
    extrainfo.trueheightadapt_factor=trueheightadapt_factor;     
    %make a -scaled- annotation picture
    [labelim, ~,~,scalebar]=MakeAnnotationPicture(pixperlane, cA,annot,stripunits,'vertical','writetext',initval,extrainfo);     
    
    %% some post-processing of the label-image
    maxLab=max(labelim(:));
    if (strcmp(char(extrainfo.type), 'L')) % 
        labelim=0*labelim+maxLab;  %remove text
    end
    %remove labeltext if type 'D'   
    if (strcmp(char(extrainfo.type),'D')) 
        labelim=0*labelim+maxLab;  %remove text, don't add color
    else  %add story color for all but 'D'      
            labelim=add_story_color(labelim,IM_field_thisim,extrainfo, pixperlane, initval); %add color codes
    end

    %% combine the label image, the art image and the scalebar
    [rL,cL, dL]=size(labelim); %re-check
    [rs,cs, ds]=size(scalebar); %re-check
    [rA,cA, rgb2]=size(artim); %re-check
    %piece of strip to add (symmetric part)        
    strw=ceil(rA*IM_field_thisim.heights_framestrip/IM_field_thisim.heights_art);
    a_strw=+round(0.6*strw);  %shift picture a little bit up
    outim=zeros(rL+2*strw,cL+cA,3)+255;
    for jj=1:3  %color
        if rgb2==3 
            outim(strw-a_strw+1:strw-a_strw+rA,:,jj)=[labelim(:,:,jj)  squeeze(artim(:,:,jj))];
        else %BW --> color
            outim(strw-a_strw+1:strw-a_strw+rA,:,jj)=[labelim(:,:,jj)  squeeze(artim(:,:))];
        end        
    end    
    %finally, add top and bottom color lines
    if 0, outim=add_top_bot_storycolor(outim, artim, IM_field_thisim,strw); end
    
    %% add info
    isart=strcmp(char(extrainfo.type),{'A'});
    issize=extrainfo.truesize_cm(2)>20;
    isscaled=~isempty(scalebar);
    if  initval.usefilenamesinprint
        add_text=isart;
    else
        add_text=isart&issize&isscaled;
    end    
    [rout,cout, ~]=size(outim); %re-check    
    if add_text
        stripheight=round(pixperlane/stripunits); %in pixels
        shift=0.6*stripheight; 
        txt_fnt=round(min([round(0.085*pixperlane) 200]));
        vertitextpos=round(rout-1.5*txt_fnt);
        vertitextpos=round(rout-1.75*txt_fnt);
        %1) paste size_text
        pos_sizetext=[cL, vertitextpos];        
        if ~initval.usefilenamesinprint 
            true_size_loc_str=[num2str(extrainfo.truesize_cm(1)), 'x'... 
                       num2str(extrainfo.truesize_cm(2)),' ' ,char(extrainfo.place)];      
        else
            true_size_loc_str=build_description(extrainfo,DB_props_thisim,IM_field_thisim,IM_props_thisim);
        end
        outim = insertText(outim,pos_sizetext,true_size_loc_str,...
            'FontSize',txt_fnt, ...
            'BoxOpacity',0.0,...
            'AnchorPoint','LeftTop',...
            'TextColor','black');        
        if initval.artdesign.add_scalebar
            %paste scalebar, if it fits
             %check that scalebar doe not exceed 0.9*imagelength           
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
        end
    end
if nargin < 2
    close all;
    sho_im = uint8(round(outim - 1));
    imshow(sho_im);
    [~]=ginput(1);
    dum=1;
end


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
    topstrip=zeros(top_h,ww,dd)+255;
    botstrip=zeros(bot_h,ww,dd)+255;
    artworkcolor=0;  
    if artworkcolor
        for cLi=1:dd            
            topstrip(:,:,cLi)=extrainfo.RGB(cLi);
            botstrip(:,:,cLi)=extrainfo.RGB(cLi);
        end
    end   
    artim=[topstrip; artim; botstrip];
    [rr_stack, ~,~]=size(artim);
    trueheightadapt_factor=rr_stack/hh;
    artim=Scale_it_cat(artim,10E6,hh);  %scale it to original height
else artim=artim;
end
    
function artim=add_borderline(artim,RGB, ew)
if nargin<3, ew=4; end
[~,~,dd]=size(artim);
if dd==1, RGB=[0]; end
for ii=1:dd
    artim(1:ew,:,ii)=RGB(ii); %top
    artim(end-ew+1:end,:,ii)=RGB(ii); %bot
    artim(:,end-ew+1:end,ii)=RGB(ii); %right
    artim(:,1:ew,ii)=RGB(ii); %left
end

function labelim=add_story_color(labelim,IM_field_thisim, extrainfo,pixperlane, initval);
    %add story color to a part of the label image
    maxLab=max(labelim(:));  %'white''
    [rr,cc]=size(labelim);
    %colorbarwidth=15;
    colorbarwidth=ceil(cc/15);
    %context field:
    RGB_section=[IM_field_thisim.context_colors_R; 
            IM_field_thisim.context_colors_G;
            IM_field_thisim.context_colors_B];
    %red field:
    RGB_sold=[ 255 0 0];    
    %yellow field:
    RGB_hasboxstory=[ 255 255 0];  
    for li=1:3 
        %last vertical strip of labelim:
        labelpartialplane=labelim(:,end-colorbarwidth:end,li);
        [rL,cL]=size(labelpartialplane);
         %extrainfo.wasitsold=1;
         if extrainfo.wasitsold     %add red dot to top right
             labelpartialplane(1: colorbarwidth,:)=RGB_sold(li);          
         end
         %add has-story color:
         if  extrainfo.hasboxstory  
            if initval.artdesign.add_colorcoding %add yellow half-field
                labelpartialplane(colorbarwidth+1:ceil(rr/2),:)=RGB_hasboxstory(li);
            else  %add yellow full field
                labelpartialplane(colorbarwidth+1:end,:)=RGB_hasboxstory(li);
            end
            
         end 
         %add context color coding
        if initval.artdesign.add_colorcoding 
            %fill the remaining white with context color 
            sel=find(labelpartialplane ==maxLab);  
            labelpartialplane(sel)=RGB_section(li);  %story color
            labelpartialplane(1:end,1)=0;  %thin black line
        end         
         %place back:
         labelim(:,end-colorbarwidth:end,li)=labelpartialplane;   
    end
    dum=1;
    
    
 function outim=add_top_bot_storycolor(outim, artim, IM_field_thisim,strw)
    [rA,cA, rgb2]=size(artim); %re-check   
     %tryout: add a  color top and bottom
     outim(1:strw,:,1)=IM_field_thisim.context_colors_R;
     outim(1:strw,:,2)=IM_field_thisim.context_colors_G;
     outim(1:strw,:,3)=IM_field_thisim.context_colors_B;
     outim(strw+rA+1:end,:,1)=IM_field_thisim.context_colors_R;
     outim(strw+rA+1:end,:,2)=IM_field_thisim.context_colors_G;
     outim(strw+rA+1:end,:,3)=IM_field_thisim.context_colors_B;
     

      
      
    
