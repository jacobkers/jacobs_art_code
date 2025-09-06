function outim=BlockDif_it(im,ho,wo);
%Aim is to estimate the roughness of a 2D-stepfitted picture for a certain
%number (hoxwo) of areas to fit.

%This function takes woxho blocks by averaging, not by
%interpolation and subtracts those blocks from the original


[h,w,d]=size(im); 
outim=zeros(h,w,d);

smallim=Deform_it(im,ho,wo);

for i=1:h
    a=ceil(i/h*ho);
    for j=1:w
        b=ceil(j/w*wo);
        for k=1:d
            outim(i,j,k)=im(i,j,k)-smallim(a,b,k);
        end    
    end
end
