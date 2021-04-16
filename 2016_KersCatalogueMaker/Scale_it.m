 function outim=Scale_it(im,ribb,direction);
%This function scales an image via interpolation
%it needs an X and an Y scale. The smallest is taken.
%Jacob 6-1-2007
[sx,sy,rgb]=size(im); %sx=height!

switch direction
    case 'height',
        rr=linspace(1,sy,ribb);
        cc=linspace(1,sx,ceil(ribb*sx/sy));
    case 'width',
        cc=linspace(1,sx,ribb);
        rr=linspace(1,sy,ceil(ribb*sy/sx));
end

%step=max([sx/h sy/w]');
    %stepsize needed to get 'initval.hgt' gridlines in old image (can be larger or smaller than 1)
[XI,YI] = meshgrid(rr,cc);

for i=1:rgb
	buf=double(im(:,:,i))+1;  %R/G or B image
	outbuf=interp2(buf,XI,YI);
	outim(:,:,i)=outbuf;
end
outim = uint8(round(outim - 1));    %---