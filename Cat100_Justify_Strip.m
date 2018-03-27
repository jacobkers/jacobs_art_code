function strip_im=Cat100_Justify_Strip( strip_im,initval);
 % As it says; 
if initval.justify==1
    strip_curve=max(strip_im)-min(strip_im);
    p=0; cnt=0;
    [r,c,d]=size(strip_im);
    crve=squeeze(mean(strip_im(:,:,1)));
    while p==0  %find first nonzero value
        if crve(c-cnt)~=initval.spacecolor, p=1; end
        cnt=cnt+1;   
    end
   shft=ceil(cnt/2);
   strip_im=[strip_im(:,c-shft+1:c,:) strip_im(:,1:c-shft,:)]; 
else
    strip_im=strip_im;
end