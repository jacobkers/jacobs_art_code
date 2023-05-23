 function [XX,YY,hh,ww]=BuildRandomWalk(IM_field,DB_props,hh,ww,jj,startpos)  
 %create a -not too long- random walk   
    %Set up random walk with periodic boundaries. 
    %Y position is rounded to integer with an offset to properly align
    %multi-lane pics
 
 if nargin < 3
     close all
     hh=200;      ww=300;
     DB_props.Lanes_to_cover=1*ones(100,1);
     IM_field.aspectratios=20*ones(100,1);
     jj=1;
     startpos='BM';
 end
    offset=0.5-mod(DB_props.Lanes_to_cover(jj),2)/2;
    xstp=0.4;
    ystp=xstp*hh/ww;
    switch startpos
        case 'center', x0=ww/2;  y0=hh/2;
        case 'BM',     x0=ww/2;  y0=1;
        case 'TL',     x0=1;  y0=hh;
    end
    
    %set up a random walk step length based on the expected image size
    normlength=sum(IM_field.aspectratios.*DB_props.Lanes_to_cover);  %length of pictures in stripwidth units
    randomwalklength=ceil(4*(normlength/(xstp*ystp)));
    
    
    %make said number of random relative steps
    dx=2*xstp*rand(randomwalklength,1)-xstp;  %random x steps
    dy=2*ystp*rand(randomwalklength,1)-ystp;  %random y steps
    
    
    %what to do on edges
    %note: the rounding sets the ordering in discrete lanes in the Y direction
    %without ceil, packing is less efficient
    
    %introduce fractionate lanefactor (FLF): instead of ceil(Y) use
    %ceil(Y*FLF)/FLF. FLF=4 allows quarter lanes etc.
    FLF=1;
    switch DB_props.Lanes_to_cover(jj)
        %case 2, FLF=0.5;
        case 0.5, FLF=2;
        case 0.25, FLF=4; 
    end
    if 1
        XX=(mod(cumsum(dx)+x0,ww));
        YY=ceil(FLF*(mod(abs(cumsum(dy)+y0),hh-1)))/FLF+offset-0.5-1/FLF;   %'top'
        
    else
        XX=(mod(cumsum(dx)+x0,ww));
        YY=ceil(hh)-ceil((FLF*mod(abs(cumsum(dy)+y0),hh)))+offset-0.5;   %'bottom '
        
    end
    
    if nargin < 3, plot(XX,YY,'o', 'MarkerSize', 2); axis tight; end