function outim=Deform_it(im,wo,ho);
%This function rescales an image in woxho blocks by averaging, not by
%interpolation. 

[h,w,d]=size(im); 
outim=zeros(ho,wo,d);

grid_h=ceil(h/ho)-1;
grid_w=ceil(w/wo)-1;

for i=1:ho
	for j=1:wo
        for k=1:d
        outim(i,j,k)=mean(mean(im(  1+grid_h*(i-1):grid_h*(i),...
                                    1+grid_w*(j-1):grid_w*(j),k)));
        end
    end
end

