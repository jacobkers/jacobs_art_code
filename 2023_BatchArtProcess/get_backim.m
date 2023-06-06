function back_im=get_backim(chan_im,flattening_order);
 switch flattening_order
     case 1 %%make a 4-corner-end-edge based flat plane
         squ=4;  %size of square
         [rr,cc]=size(chan_im);
         [XX,YY]=meshgrid(1:cc,1:rr);
         LT=mean(mean(chan_im(end-squ:end,1:squ)));
         RT=mean(mean(chan_im(end-squ:end,end-squ:end)));
         LB=mean(mean(chan_im(1:squ,1:squ)));
         RB=mean(mean(chan_im(1:squ,end-squ:end)));
         SquXX=repmat([1 cc],2,1);
         SquYY=repmat([1 rr]',1,2);
         SquZZ=[[LB RB];[LT RT]]; 
         back_im=interp2(SquXX,SquYY,SquZZ,XX,YY);
         back_im=back_im-median(SquZZ(:));  %only remove the tilt
 end   
     