function back_im=get_edge_correction(chan_im,flattening_order);
[rr,cc]=size(chan_im);
[XX,YY]=meshgrid(1:cc,1:rr);
 if  flattening_order == 1 %%make a 4-corner-end-edge based flat plane
         squ=4;  %size of square         
         
         LT=mean(mean(chan_im(end-squ:end,1:squ)));
         RT=mean(mean(chan_im(end-squ:end,end-squ:end)));
         LB=mean(mean(chan_im(1:squ,1:squ)));
         RB=mean(mean(chan_im(1:squ,end-squ:end)));
         SquXX=repmat([1 cc],2,1);
         SquYY=repmat([1 rr]',1,2);
         SquZZ=[[LB RB];[LT RT]]; 
         back_im=interp2(SquXX,SquYY,SquZZ,XX,YY);
         back_im=back_im-median(SquZZ(:));  %only remove the tilt
 else
    edg=3;
    TopPrf=(get_edge_profile(chan_im(end-edg:end,:),1,flattening_order))';
    BotPrf=(get_edge_profile(chan_im(1:edg,:),1,flattening_order))'; 
    TB_ZZ=[TopPrf ; BotPrf];
    [TB_XX,TB_YY]=meshgrid(1:cc,[1 rr]);
    top_bot_back_im=interp2(TB_XX,TB_YY,TB_ZZ,XX,YY);
    
    LeftPrf=get_edge_profile(chan_im(:,1:edg),2,flattening_order);       
    RightPrf=get_edge_profile(chan_im(:,end-edg:end),2,flattening_order);
    LR_ZZ=[LeftPrf  RightPrf];
    [LR_XX,LR_YY]=meshgrid([1 cc],1:rr);
    left_right_back_im=interp2(LR_XX,LR_YY,LR_ZZ,XX,YY);
    back_im=(top_bot_back_im+left_right_back_im)/2;
    back_im=back_im-median(chan_im(:));  %only remove the tilt
 end
    