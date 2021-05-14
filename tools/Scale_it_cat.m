function outim=Scale_it_cat(im,w,h);
% 'Use this section for a Quicksheet'
%------------------------------------------------------------------
    %This function scales an image via interpolation
    %it needs an X and an Y scale. The smallest is taken.
    %Jacob 6-1-2007
% 'End of Quicksheet section'

[sr,sc,rgb]=size(im); %sr=height!
[smallestsize,idx]=min([w h]);

if idx==1;
    colsampling=linspace(1,sc,w);
    rowsampling=linspace(1,sr,round(w*sr/sc));
else
    rowsampling=linspace(1,sr,h);
    colsampling=linspace(1,sc,round(h*sc/sr));    
end

    %stepsize needed to get 'initval.hgt' gridlines in old image (can be larger or smaller than 1)
[XI,YI] = meshgrid(colsampling, rowsampling);

for i=1:rgb
	buf=double(im(:,:,i))+1;  %R/G or B image
	outbuf=interp2(buf,XI,YI);
	outim(:,:,i)=outbuf;
end
outim = uint8(round(outim - 1));   

if nargin <3
    figure(1); subplot(1,2,1); imshow(loadim); shading flat;
    figure(1); subplot(1,2,2); imshow(outim); shading flat
end