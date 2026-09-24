function label_im=MakeLabelPicture(targetheight,annot,orientation,initval,extrainfo)
%this function builds a graphical caption field
%Jacob 2021
close all;
if nargin < 2
    initval.numbersize=1*[40 90];
    targetheight=165;    
    annot='Hfst.3.1 Kloostertuinerdammerdrekstan';     
    orientation='horizontal';  
    extrainfo.RGB=[255	200	200]; 
end
%generalize to text
if isnumeric(annot)
    annot=num2str(annot);
end

letter_AR=2.2;  %estimate
N_letters=length(annot);
%per_character space, estimated:
h0=targetheight;
w0=ceil(h0/letter_AR);
%2 lines
lnes=1;
pos=[1, -ceil(0.35*h0/2)];  
numbered_field=ones(h0,ceil(w0*(N_letters)));
             numbered_field = insertText(numbered_field,pos,annot,...
            'FontSize',ceil(0.8*h0/lnes), ...
            'BoxOpacity',0.0,...
            'AnchorPoint','LeftTop', ...
            'TextColor','black'); 
        
[~,~,dd]=size(numbered_field);
%build image meant to cover one strip unit
switch orientation
    case 'horizontal'
        blanco=0*numbered_field+max(numbered_field(:));
        [hb,wb,dd]=size(blanco);
        blanco_top=zeros(ceil(hb/10),wb,dd)+max(numbered_field(:));
        blanco_bot=zeros(ceil(hb/10),wb,dd)+max(numbered_field(:));
        label_im=[blanco_top; numbered_field ; blanco_bot];       
    case 'vertical', 
        blanco=0*numbered_field+max(numbered_field(:));
        [hb,wb,dd]=size(blanco);
        blanco_top=zeros(ceil(hb/5),wb,dd)+max(numbered_field(:));
        blanco_bot=zeros(ceil(hb/10),wb,dd)+max(numbered_field(:));
        numbered_field=[blanco_top; numbered_field ; blanco_bot];
        for ii=1:dd
            buf(:,:,ii)=flipud((numbered_field(:,:,ii))');
        end
        label_im=buf;
end
label_im=Scale_it_cat(label_im,10E6,targetheight);
%colorize
maxLab=max(label_im(:));
for li=1:3 
    labelplane=label_im(:,:,li);
    sel=find(labelplane ==maxLab);
    labelplane(sel)=extrainfo.RGB(li);
    label_im(:,:,li)=labelplane;
end

if 0 %black line  
    edge_width1=2;
    edge_width2=2;
    RGB=[0 0 0];
    for ii=1:3
        label_im(1:edge_width1,:,ii)=RGB(ii); %top
        label_im(end-edge_width2+1:end,:,ii)=RGB(ii); %bot
        label_im(:,end-edge_width2+1:end,ii)=RGB(ii); %right
        label_im(:,1:edge_width1,ii)=RGB(ii); %left
    end
end

if nargin<2
    imshow((label_im));
    %shading flat, colormap bone; axis equal ; axis tight; pause(0.3);
end

 
