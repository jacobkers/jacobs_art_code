function picout=add_ellipsoid_gaussian(picin,x,y,x0,y0,thetadeg,eccweight,sig1,sig2,initval);
%Add a rotated elliptical spot
picout=picin;
    theta=thetadeg*pi/180;
    [r,c]=size(picin);
    xc=x-x0;
    yc=y-y0;
    %select a square of local coordinates
    ee=initval.GaussLongAxis;
    sel=find((abs(xc)<=ee)&...
             (abs(yc)<=ee));   
    %avoid edges
    pixelarea=length(sel);
    if pixelarea==(2*ee)^2  
        lox=min(x(sel));
        hix=max(x(sel));
        loy=min(y(sel));
        hiy=max(y(sel));
        %local coordinates       
        subx=xc(sel); subx = reshape(subx,2*ee,2*ee);
        suby=yc(sel);  suby = reshape(suby,2*ee,2*ee); 
        %rotated local coordinates
        rotx=subx*cos(theta)+suby*sin(theta);
        roty=-subx*sin(theta)+suby*cos(theta);
        picout(loy:hiy,lox:hix)=picin(loy:hiy,lox:hix)+eccweight*exp(-((rotx/sig1).^2+(roty/sig2).^2));
    end