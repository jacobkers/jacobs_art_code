function outim=Pad_Edges(im)
% 'Use this section for a Quicksheet'
%------------------------------------------------------------------
    %This function extends the outer edges of an image with the same color
    %as the outer edges, for printing purposes
% 'End of Quicksheet section'

edg=4;            %amount of rows used for padding profile
PadRelWidth=0.2; %relative width (to original) of padded edges
EndRatio=1; %150/105 ; %if other than 1, pad files such that this is aspect ratio; width is leading
ForceEqualSize=0; 
ForceW=2500; 
ForceH=ceil(ForceW/EndRatio);

im=double(im);
[hh,ww,dd]=size(im);
hh=round(hh);
ww=round(ww);
padwidth=ceil(PadRelWidth*hh);

for ii=1:dd  %for all colors; build pad edges 
    %(naming based on plot visibility) 
    chan_im=(flipud(im(:,:,ii)));
    [rr,cc]=size(chan_im);
    flattening_order=1;
    [padded_chan_im, backim]=Flatten_It(chan_im, flattening_order);     
 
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

%% finally, do some enhancing
padim=double(padim);
%padim=Enhance_it(padim,rr/2,cc/2,rr,cc,'MaxContrast');
padim=Enhance_it(padim,rr/2,cc/2,rr,cc,'WhiteEdges');
padim(padim>255)=255;

padim=flipud(padim);
padim = uint8(round(padim - 1));

if ForceEqualSize
    outim=Deform_it(padim,ForceW,ForceH);
else
    outim=padim;
end

% 
if 0 %nargin < 1
    figure(1);  imshow(im); shading flat; title('Original')
    figure(2);  imshow(outim); shading flat; title('Padded with Self');
    [~]=ginput(1);
end;

function OutPrf=GetProfile(InArea,dims,odr);
Prfsmz=smooth(mean(InArea,dims),15);  %pad left
axz=(1:length(Prfsmz))';
OutPrf=polyval(polyfit(axz,Prfsmz,odr),axz);
dum=1;

 



