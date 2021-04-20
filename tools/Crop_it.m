
function outim=Crop_it(im,w0,h0,w,h);
%This function picks a section of an image
%Jacob 2011
[~,~,cl]=size(im);
if cl==1
    outim=im(h0:h0+h- 1,w0:w0+w-1);
else
	for i=1:cl
		outim(:,:,i)=im(h0:h0+h-1,w0:w0+w-1,i);
	end
end
%outim = uint8(round(outim - 1));
% imshow(outim);
% pause(1);
end