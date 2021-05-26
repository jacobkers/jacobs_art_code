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
        
        %some pre-cooking
        midval=(max(plne(:))+min(plne(:)))/2;
        plne(plne<midval)=midval;
        
        
        [flag,cleanprf]=prf_outlier_flag(-plne(:),2.5,0.7,'positive',0);
        [paperhist,binz]=hist(plne(flag==1),50);
        [~,idx1]=max(paperhist); 
        papertone=binz(idx1);
        inkpixels=find(flag==0);
        plne(inkpixels)=NaN;
        
        for ii = 1:Lri           
            for jj = 1:Lci            
            RR=((XX-XXi(ii,jj)).^2+(YY-YYi(ii,jj)).^2).^0.5;
            sel=find(RR<radius);
            medsqu=nanmedian(plne(sel));
            ipol_im(ii,jj)=medsqu;
            end
        end
        im_back(:,:,di)=interp2(XXi,YYi,ipol_im,XX,YY, 'linear');
         %im_back(:,:,di) = (JKD2_IM_smoothJK(im_back(:,:,di),1.4*rs)); %smoothing
    end
    dum=1;
    
