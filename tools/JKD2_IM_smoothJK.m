function blur_matrix=JKD2_IM_smoothJK(matrixdata,w);
    %blur a 2D matrix. JacobKers2013

    if nargin<2
        w=10;
        matrixdata=ones(200,200);
        matrixdata(50:150,50:150)=10;
    end
    if w>0
        %make a kernel image
        [X,Y]=meshgrid(1:6*w,1:6*w);
        [r,c]=size(X);
        R=((X-c/2).^2+(Y-r/2).^2).^0.5;
        blur_kernel=(2^32-1)*exp(-(R.^2/w^2))./sum(sum(exp(-(R.^2/w^2)))); % make a gaussian blob kernel
        blur_kernel=blur_kernel/sum(blur_kernel(:));
        scale=(2^32-1)/range(matrixdata(:));
        offz=min(matrixdata(:));
        m1=round((matrixdata-offz)*scale);
        im = uint32(round(m1' - 1));
        blur_im=imfilter(im, blur_kernel,'replicate');
        blur_matrix=(double(blur_im)+1)'/scale+offz; 
    else
        blur_matrix=matrixdata;
end
