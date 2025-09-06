function all_im=Pastit(all_im,pastim,c0);
    %pre-check size
    [rr,cc,~]=size(all_im);

    %paste it
    [~,cp,d]=size(pastim);
    if d>1 %color
            all_im(:,c0:c0+cp-1,:)=pastim;
    else
        for t=1:3  %black-white
            all_im(:,c0:c0-1+cp,t)=pastim;
        end
    end  
    
    
    