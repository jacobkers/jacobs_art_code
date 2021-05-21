  function im_back=GetCanvasImage(im,radius)
    %JWJK_C:-------------------------------------------------------------------
    %Title: Get a background illumination image.
    %Summary: 
    %Background Correction: take the medians of 
    %sub_regions or 'tiles' and  smooth the result. The resulting image is
    %taken as representative for an uneven illumination background
    %Input: image, number of tiles per image width
    %Output: background image, same size as original
    %Reference: Cees Dekker Lab, Project: MinED; researcher Grzegorz Pawlik; 
    %code designed & written Jacob Kerssemakers 2016 
    %:JWJK_C-------------------------------------------
   
    %do this:
%     make equidistant grid from 1 to end
%     find per point, nearby ones (in circel radius)
%     get median
%     build background im
%     then interpolate
    
    im_back=0*im;

    [rr,cc,dd]=size(im);
    r_pts=max([2 round(rr/radius)]);    
    c_pts=max([2 round(cc/radius)]);
    
    rws_ipol=linspace(1,rr,r_pts);
    Lri=length(rws_ipol);
    
    col_ipol=linspace(1,cc,c_pts);
    Lci=length(col_ipol);
    
    [XX,YY]=meshgrid(1:cc,1:rr);
    [XXi,YYi]=meshgrid(col_ipol,rws_ipol);
    
    
    
    %divide the image in near-equal parts
    for di=1:dd
        ipol_im=zeros(Lri,Lci);
        plne=im(:,:,di);
        for ii = 1:Lri
            
            for jj = 1:Lci            
            RR=((XX-XXi(ii,jj)).^2+(YY-YYi(ii,jj)).^2).^0.5;
            sel=find(RR<radius);
            medsqu=median(plne(sel));
            
            ipol_im(ii,jj)=medsqu;
            end
        end
        im_back(:,:,di)=interp2(XXi,YYi,ipol_im,XX,YY, 'linear');
         %im_back(:,:,di) = (JKD2_IM_smoothJK(im_back(:,:,di),1.4*rs)); %smoothing
    end
    dum=1;
    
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
