function outim=Make_Gray(im)
% 'Use this section for a Quicksheet'
%------------------------------------------------------------------
   %make gray value image
% 'End of Quicksheet section'


im=double(im);
[~,~,dd]=size(im);

outim=double(0*im(:,:,1));
for ii=1:dd  %for all colors; 
    chan_im=(flipud(im(:,:,ii)));
    [rr,cc]=size(chan_im);
    flattening_order=10;
    [chan_im, ~]=Flatten_It(chan_im, flattening_order); 
    outim=outim+double(chan_im)/dd;
end
%% finally, do some enhancing

outim=double(outim);
outim=Enhance_it(outim,rr/2,cc/2,rr,cc,'WhiteEdges');
outim=Enhance_it(outim,rr/2,cc/2,rr,cc,'MaxContrast');
outim(outim>255)=255;

outim=flipud(outim);
outim = uint8(round(outim - 1));

% 
if 0 %nargin < 1
    figure(1);  imshow(im); shading flat; title('ori')
    figure(2);  imshow(outim); shading flat; title('gray');
    [~]=ginput(1);
end

function OutPrf=GetProfile(InArea,dims,odr);
Prfsmz=smooth(mean(InArea,dims),15);  %pad left
axz=(1:length(Prfsmz))';
OutPrf=polyval(polyfit(axz,Prfsmz,odr),axz);
dum=1;

 



