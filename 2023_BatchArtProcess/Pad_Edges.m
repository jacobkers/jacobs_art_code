function outim=Pad_Edges(orim)
% 'Use this section for a Quicksheet'
%------------------------------------------------------------------
    %This function extends the outer edges of an image with the same color
    %as the outer edges, for printing purposes
% 'End of Quicksheet section'

if nargin <1
    close all;
    pth='D:\jkerssemakers\My Documents\JK Art Recent\Art_Matlab And Templates\2013 BatchFileCropper\Cropped\';
    nme='IMG_20170608_100432_Cropped.jpg';
    %nme='2017_05_09 01 Scilly Old Town.jpg';
   
    orim=imread(strcat(pth,nme))+1;    
end

edg=4;            %amount of rows used for padding profile
PadRelWidth=0.01; %relative width (to original) of padded edges
EndRatio=1; %150/105 ; %if other than 1, pad files such that this is aspect ratio; width is leading

ForceEqualSize=0; 
ForceW=2500; 
ForceH=ceil(ForceW/EndRatio);

if 0  %just to gain debug time
    ww=500;
    hh=500;
    im=double(Scale_it(orim,ww,hh));
else
    im=orim;
end
im=double(im);

[hh,ww,dd]=size(im);
hh=round(hh);
ww=round(ww);

padwidth=ceil(PadRelWidth*hh);


for ii=1:dd  %for all colors; build pad edges 
    %(naming based on plot visibility) 
    Chanim=flipud(im(:,:,ii));
    [rr,cc]=size(Chanim);
    [padded_chan_im, backim]=Flatten_It(Chanim);
    padded_chan_im=Enhance_it(padded_chan_im,rr/2,cc/2,rr,cc,'WhiteEdges');
    padded_chan_im=Enhance_it(padded_chan_im,rr/2,cc/2,rr,cc,'MaxContrast');
    padded_chan_im=Enhance_it(padded_chan_im,rr/2,cc/2,rr,cc,'BrightEdges');
    padded_chan_im(padded_chan_im>255)=255;
 
    odr=8;
    LeftPrf=GetProfile(padded_chan_im(:,1:edg),2,odr);           %pad left
    LeftPad=repmat(LeftPrf,1,padwidth);
    padded_chan_im=[LeftPad padded_chan_im];
    
    BotPrf=GetProfile(padded_chan_im(1:edg,:),1,odr);            %pad bottom
    BotPad=repmat(BotPrf',padwidth,1);
    padded_chan_im=[BotPad ; padded_chan_im];
       
    RightPrf=GetProfile(padded_chan_im(:,end-edg:end),2,odr);   %pad right
    RightPad=repmat(RightPrf,1,padwidth);
    padded_chan_im=[padded_chan_im RightPad];
    
    TopPrf=GetProfile(padded_chan_im(end-edg:end,:),1,odr);   %pad top
    TopPad=repmat(TopPrf',padwidth,1);
    padded_chan_im=[padded_chan_im; TopPad];
    
if EndRatio ~=1;  %crop to meet (nearby) aspect ratio
    [rr,cc]=size(padded_chan_im);
    rr_target=round(cc/EndRatio);
    halfdif=ceil(rr_target-rr);
    if halfdif>1  %pad with outer rows
        padded_chan_im=[repmat(padded_chan_im(1,:),halfdif,1);...
               padded_chan_im;...
               repmat(padded_chan_im(end,:),halfdif,1)];
    end
    if halfdif<-1  %crop outer rows
        padded_chan_im=padded_chan_im(abs(halfdif)+1:end-abs(halfdif),:);        
    end  
end    
if ii==1 
        padim=repmat(padded_chan_im,1,1,dd);; 
    else
        padim(:,:,ii)=padded_chan_im;
    end
end   

padim=flipud(padim);
padim = uint8(round(padim - 1));

if ForceEqualSize
    outim=Deform_it(padim,ForceW,ForceH);
else
    outim=padim;
end
% 
if 0 %nargin < 1
    figure(1);  imshow(orim); shading flat; title('Original')
    figure(2);  imshow(outim); shading flat; title('Padded with Self');
    [~]=ginput(1);
end;

function OutPrf=GetProfile(InArea,dims,odr);
Prfsmz=smooth(mean(InArea,dims),15);  %pad left
axz=(1:length(Prfsmz))';
OutPrf=polyval(polyfit(axz,Prfsmz,odr),axz);
dum=1;

 



