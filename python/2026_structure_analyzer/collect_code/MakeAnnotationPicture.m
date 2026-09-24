function [pre_im,hh_out,cc_out,scalebar]=MakeAnnotationPicture(targetheight,art_width_pix,annot,stripunits,orientation,modus,initval,extrainfo)
%this function builds a graphical caption field
%Jacob 2016-2021

Lstr=22;
whitetop=0;  %add extra whitespace (within one-strip height
if nargin < 2
    initval.numbersize=1*[40 90];
    targetheight=165;
    art_width_pix=800;
    close all;
    stripunits=6;
    annot=[{'Fig.99.33 Hfst.11.5'}];     
    orientation='vertical';
    %orientation='horizontal';
    modus='calculate';
    modus='writetext';
    if  strcmp(modus, 'writetext')  %build real output    
        extrainfo.hasboxstory=1;
        extrainfo.wasitsold=1;
        extrainfo.truesize_cm=[30 255];
        extrainfo.technique='Oil/Acrylic';    
        extrainfo.type={'A'};
        extrainfo.RGB=[195.95 175.72 166.31]; 
        if ~isfield(extrainfo, 'trueheightadapt_factor')
            extrainfo.trueheightadapt_factor=1;
        end
    end
end

%generalize to text
if isnumeric(annot)
    annot=num2str(annot);
end

%Lstr=length(annot);

%2 load corresponding pictures
%per_character space, estimated
h0=initval.artdesign.numbersize(2);  
w0=initval.artdesign.numbersize(1);
%2 lines
lnes=1;
% pos=[[1, -ceil(0.35*h0/2)];...
%      [1, -ceil(0.35*h0/2)+1*h0/2]]; 
pos=[1, -ceil(0.35*h0/2)];
pos=[1, -ceil(0.6*h0/2)];
numberpic_width=Lstr;  
numbered_field=ones(h0,ceil(w0*(numberpic_width)));
if strcmp(modus, 'writetext')  %build real output
    switch extrainfo.hasboxstory
        case 0
             numbered_field = insertText(numbered_field,pos,...
                       annot,...
            'FontSize',ceil(0.7*h0/lnes), ...
            'BoxOpacity',0.0,...
            'AnchorPoint','LeftTop', ...
            'TextColor','black'); 
        case 1
            if 0
            numbered_field = insertText(numbered_field,pos,annot,...
            'FontSize',ceil(0.7*h0/lnes),...
            'AnchorPoint','LeftTop',...
            'TextColor','black',...
             'BoxColor','yellow');
            else
             numbered_field = insertText(numbered_field,pos,annot,...
            'FontSize',ceil(0.7*h0/lnes),...
            'AnchorPoint','LeftTop',...
            'TextColor','black',...
             'BoxOpacity',0.0);
            end
    end
end    
[~,~,dd]=size(numbered_field);
%build image meant to cover one strip unit
switch orientation
    case 'horizontal'
        blanco=0*numbered_field+max(numbered_field(:));
        [hb,wb,dd]=size(blanco);
        blanco_top=zeros(ceil(hb/10),wb,dd)+max(numbered_field(:));
        blanco_bot=zeros(ceil(hb/10),wb,dd)+max(numbered_field(:));
        pre_im=[blanco_top; numbered_field ; blanco_bot];       
    case 'vertical', 
        blanco=0*numbered_field+max(numbered_field(:));
        [hb,wb,dd]=size(blanco);
        blanco_top=zeros(ceil(hb/6),wb,dd)+max(numbered_field(:));
        blanco_bot=zeros(ceil(hb/6),wb,dd)+max(numbered_field(:));
        numbered_field=[blanco_top; numbered_field ; blanco_bot];

        for ii=1:dd
            buf(:,:,ii)=flipud((numbered_field(:,:,ii))');
        end
        pre_im=buf;
end
if whitetop>0
    blanco=0*pre_im+max(pre_im(:));
    blanco=repmat(blanco, whitetop,1);
    pre_im_onestrip=[blanco; pre_im];    
else
    pre_im_onestrip=pre_im;  
end
[rL,cL,~]=size(pre_im_onestrip);

if 0&&strcmp(modus, 'writetext')  %build real output
    if  extrainfo.hasboxstory  %yellow field
          pre_im_onestrip(ceil(cL/4):4* ceil(cL/4),ceil(cL*(1-1/4)):cL,1)=255; 
          pre_im_onestrip(ceil(cL/4):4* ceil(cL/4),ceil(cL*(1-1/4)):cL,2)=0;   
          pre_im_onestrip(ceil(cL/4):4* ceil(cL/4),ceil(cL*(1-1/4)):cL,3)=0;      
    end 
     if extrainfo.wasitsold     %add red dot to top right
          pre_im_onestrip(1:ceil(cL/4),ceil(cL*(1-1/4)):cL,1)=255; 
          pre_im_onestrip(1:ceil(cL/4),ceil(cL*(1-1/4)):cL,2)=0;   
          pre_im_onestrip(1:ceil(cL/4),ceil(cL*(1-1/4)):cL,3)=0;  
     end
end 
%add strips for multi-lanes
if stripunits>1
    blanco=0*pre_im_onestrip+max(pre_im_onestrip(:));
    blancostack=repmat(blanco, (stripunits-1),1);
    pre_im=[blancostack; pre_im_onestrip];
else
    pre_im=pre_im_onestrip;
end
switch modus
    case 'writetext'        
        %build scale bar
         if ~isempty(extrainfo.truesize_cm)
             [rp,cp,dp]=size(pre_im);
             art_width_cm=extrainfo.truesize_cm(2);
             pix_per_cm=art_width_pix/art_width_cm;
             isart=strcmp(char(extrainfo.type),{'A'});             
             %build the scalebar
             issize=art_width_cm>20;  %no scale bar for small work            
             L_unit=10; %in cm             
             reps_default=floor(art_width_cm/6/L_unit); %default length
             if reps_default>0, reps=reps_default; else reps=1;end; %lower limit
             L_bar=reps*L_unit;  %in cm             
             if L_bar>art_width_cm/2; L_bar=0;end  %no bar for small works
             if isart&issize&reps>0   
                 scalebar_bw=(Make_scalebar(targetheight, stripunits,pix_per_cm,L_bar,L_unit)); 
                 [rs,cs, ds]=size(scalebar_bw); %re-check
                 cropit=min([cs ceil(art_width_pix/2)]);
                 scalebar_bw=scalebar_bw(:,1:cropit);
                 scalebar=repmat(scalebar_bw,1,1,dp);
             else
                 scalebar=[];
             end
         end

        %finalize
        pre_im=Scale_it_cat(pre_im,10E6,targetheight*stripunits);
        pre_im=round(pre_im/max(pre_im(:)));
        [hh_out,cc_out,~]=size(pre_im);
        pre_im=uint8(255*pre_im - 1);
    case 'calculate'
        [hh_pre,cc_pre,~]=size(pre_im);
        pre_im=[];
        scalebar=[];
        scalar=stripunits*hh_pre/targetheight;
        hh_out=round(hh_pre/scalar);
        cc_out=round(cc_pre/scalar);
        dum=1;
end

if nargin<2
    fakim=100+ones(targetheight,art_width_pix,dd);
    fakim(:,:,1)=0;
    switch modus
        case 'writetext'
            total_im=[pre_im fakim];
        case 'calculate'
            total_im=[zeros(hh_out,cc_out) fakim];
    end
    imshow((double(total_im)));
    shading flat, colormap bone; axis equal ; axis tight; pause(0.3);
end

 
