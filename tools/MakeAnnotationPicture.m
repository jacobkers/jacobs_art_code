function [pre_im,hh_out,cc_out]=MakeAnnotationPicture(hh_in,cc_in,annot,stripunits,orientation,modus,initval,extrainfo)
%this function builds a grapical caption field
%Jacob 2016-2021

Lstr=22;
whitetop=0;  %add extra whitespace (within one-strip height
if nargin < 2
    initval.numbersize=1*[40 90];
    hh_in=350;
    cc_in=800;
    close all;
    stripunits=1;
    annot=[{'Hfst.11.5-Fig.5.33'}];     
    orientation='vertical';
    %orientation='horizontal';
    modus='calculate';
    modus='writetext';
    extrainfo.hasboxstory=1;
    extrainfo.wasitsold=1;
end

%generalize to text
if isnumeric(annot)
    annot=num2str(annot);
end

%Lstr=length(annot);

%2 load corresponding pictures
%per_character space, estimated
h0=initval.numbersize(2);  
w0=initval.numbersize(1);
%2 lines
lnes=1;

% pos=[[1, -ceil(0.35*h0/2)];...
%      [1, -ceil(0.35*h0/2)+1*h0/2]]; 
pos=[1, -ceil(0.35*h0/2)];
numberpic_width=Lstr;  
numbered_field=ones(h0,ceil(w0*(numberpic_width)));
if strcmp(modus, 'writetext')  %build real output
    switch extrainfo.hasboxstory
        case 0,
             numbered_field = insertText(numbered_field,pos,...
                       annot,...
            'FontSize',ceil(0.9*h0/lnes), 'BoxOpacity',0.0,...
            'AnchorPoint','LeftTop', 'TextColor','black'); 
        case 1, 
            numbered_field = insertText(numbered_field,pos,...
                       annot,...
            'FontSize',ceil(0.9*h0/lnes),...
            'AnchorPoint','LeftTop', 'TextColor','black','BoxColor','yellow');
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
        blanco_top=zeros(ceil(hb/5),wb,dd)+max(numbered_field(:));
        blanco_bot=zeros(ceil(hb/10),wb,dd)+max(numbered_field(:));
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

% if extrainfo.wasitsold  %add red dot
%         [rL,cL,~]=size(labelim);
%         outim(1:ceil(cL/4),ceil(cL*(1-1/4)):cL,2:3)=0;  
% end

%add strips for multilanes
if stripunits>1
    blanco=0*pre_im_onestrip+max(pre_im_onestrip(:));
    blancostack=repmat(blanco, (stripunits-1),1);
    pre_im=[blancostack; pre_im_onestrip];
else
    pre_im=pre_im_onestrip;
end






%%% under construction--------------------------
switch modus
    case 'writetext' 
        pre_im=Scale_it_cat(pre_im,10E6,hh_in);
        pre_im=round(pre_im/max(pre_im(:)));
        [hh_out,cc_out,~]=size(pre_im);
        pre_im=uint8(255*pre_im - 1);
    case 'calculate'
        [hh_pre,cc_pre]=size(pre_im);
        pre_im=[];
        scalar=hh_pre/hh_in;
        hh_out=round(hh_pre/scalar);
        cc_out=round(cc_pre/scalar);
end
if nargin<2
    fakim=100+ones(hh_in,cc_in,dd);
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

