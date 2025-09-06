  function im_paper=GetCanvasImage_quick(im)
    %quick estimate of paper tone
    
    im_paper=im;
    greyim=mean(im,3);

    [flag,cleanprf]=prf_outlier_flag(-greyim(:),2.5,0.7,'all',0);
    [paperhist,binz]=hist(greyim(flag==1),50);
    [~,idx1]=max(paperhist); 
    papertone=binz(idx1);
    paperspread=std(greyim(flag==1));
    paperpixels=find(flag==1);
    inkpixels=find(flag==0);
    greyim(inkpixels)=papertone;
    
    [r,c]=size(greyim);
        grey_hor=nanmedian(greyim,1);  % mediancurve along cols
        grey_ver=nanmedian(greyim,2)'; % mediancurve along rows
        grey_plane=...
            (repmat(grey_hor,r,1)+...
             repmat(grey_ver',1,c))/2;     % averaged double-curved plane
    
    if 1
        subplot(3,1,1); bar(binz, paperhist);
        subplot(3,1,2); pcolor(greyim); shading flat, colormap bone;
        subplot(3,1,3); pcolor(grey_plane); shading flat, colormap bone;
        
    end

    [rr,cc,dd]=size(im);
   