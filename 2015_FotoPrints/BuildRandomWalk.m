 function [XX,YY,hh,ww]=BuildRandomWalk(imstoplace,hh,ww,jj,startpos)  
 %create a -not too long- random walk   
    %Set up random walk with periodic boundaries. 
    %Y position is rounded to integer with an offset to properly align
    %multi-lane pics
 
 if nargin < 3
     close all
     hh=200;      ww=300;
     imstoplace.lanes=1*ones(100,1);
     imstoplace.aspectratios=20*ones(100,1);
     jj=1;
     startpos='BM';
 end
    offset=0.5-mod(imstoplace.lanes(jj),2)/2;
    xstp=0.4;
    ystp=xstp*hh/ww;
    switch startpos
        case 'center'
            x0=ww/2;
            y0=hh/2;
        case 'BM'
            x0=ww/2;
            y0=1;
    end
    normlength=sum(imstoplace.aspectratios.*imstoplace.lanes);  %length of pictures in width units
    randomwalklength=ceil(5*(normlength/(xstp*ystp)));
    dx=2*xstp*rand(randomwalklength,1)-xstp;
    dy=2*ystp*rand(randomwalklength,1)-ystp;
    
    if 0
        XX=(mod(cumsum(dx)+x0,ww));
        YY=ceil(mod(cumsum(dy)+y0,hh))+offset-0.5;   %'periodic '
    else
        XX=(mod(cumsum(dx)+x0,ww));
        YY=ceil(hh)-ceil(mod(abs(cumsum(dy)+y0),hh))+offset-0.5;   %'bounce '
    end
    
    
    if nargin < 3, plot(XX,YY,'o', 'MarkerSize', 2); axis tight; end