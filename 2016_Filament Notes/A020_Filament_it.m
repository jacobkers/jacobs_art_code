function fr1=A020_Filament_it(points,fr,initval);
%Build a 'filament' image from a collection of detected points; 
%This is done by point for point:
%1) select a cluster of nearby points; calculate 2D moment direction & COM
%position
%2) by adding a elliptical Gaussian spot according to location and
%direction
%3 All Gaussians added yields a smooth pattern enhancing filaments



if nargin<3;  %TEST MODE    
    initval.impth='D:\jkerssemakers\My Documents\JK Art Recent\2016_09 Notes\Images\';
    initval.filamentimagepth=strcat(initval.impth,'Filaments\');
    initval.imname='IMAG6261.jpg';
    initval.GaussLongAxis=20;
    initval.GaussShortAxis=5;
    initval.GaussSearchRadius=40;
    initval.weighpointsbyintensity=0;    
    imsz=500;
    pts=200;
    fr=ones(500,500);
    x=linspace(10,imsz-10,pts)';
    y=imsz/2*(1+0.25*rand(pts,1))+imsz/3*sin(x/imsz*2*pi);
    I=rand(pts,1);
    points=[x y I];
end

    ls=length(points);
    [r,c]=size(fr);
    fr1=0*fr;
    [xfr,yfr]=meshgrid(1:c,1:r);                   
    x=points(:,1); y=points(:,2); I=points(:,3);
     %-----------------------------------

    for j=1:ls
       if j==ls %mod(j,200)==0, 
       %if mod(j,1000)==0, 
           ls-j
           toc
           %close(gcf); figure;
           %pcolor(flipud(fr1)); shading flat; colormap hot, axis equal;
           %title('The writings is on the wall');
           
            outname=strcat(initval.imname(1:end-4),'Filament',num2str(j,'% 5.0f'),'.jpg');
            %scL=125/max(imDC(:));
            imout=double((fr1));
            imout=255-(imout-min(imout(:))/range(imout(:)))*125;
            imout=uint8((imout)-1);
            imwrite(imout,strcat(initval.filamentimagepth,outname)); 
        dum=1;
           pause(0.2);
           tic
       end
       if mod(j,100)==0, 
        disp('points to go'), disp(ls-j); 
        disp('last nearpoints'), disp(length(nearpoints));
    end
       x0=points(j,1); y0=points(j,2); r0=initval.GaussSearchRadius;     
       nearpoints=get_near_points(x0,y0, r0, points);
       %if enough points, calculate angular moment: 
       if length(nearpoints(:,1))>2              
           %plot(nearpoints(:,1),nearpoints(:,2), 'o'); hold on;
           [xm,ym,theta,ecc]=JKD2_XY_calculate2Dmomentpoints(nearpoints,initval.weighpointsbyintensity);          
           %-----------------plot menu  
           cs=r0*cos(pi*theta/180);
           sn=r0*sin(pi*theta/180);
           xx=[xm-cs xm+cs]; yy=[ym-sn ym+sn];

           theta2=90+theta;
           cs2=r0*cos(pi*theta2/180);
           sn2=r0*sin(pi*theta2/180);
           xx2=[xm-cs2 xm+cs2]; yy2=[ym-sn2 ym+sn2];

           sig1=initval.GaussLongAxis;
           sig2=initval.GaussShortAxis;
           
           eccweight=ecc.^8;
           if ecc>0.3  %linear feature
                fr1=add_ellipsoid_gaussian(fr1,xfr,yfr,xm,ym,theta,eccweight,sig1,sig2,initval);
           end
       end
    end
    
    
    if nargin<3;  %TEST MODE
        close all;
        pcolor(fr1); shading flat; colormap hot, hold on;
        plot(x,y,'w*');
        title('''JK2D IM Filament it'' DEMO RESULT');
        fr1=1;
    end
    
    fr1=fr1';
    
    
        
function picout=add_ellipsoid_gaussian(picin,x,y,x0,y0,thetadeg,eccweight,sig1,sig2,initval);
%Add a elliptical spot unless no eccentricity
picout=picin;
    theta=thetadeg*pi/180;
    [r,c]=size(picin);
    xc=x-x0;
    yc=y-y0;
    ee=initval.GaussLongAxis;
    sel=find((abs(xc)<=ee)&...
             (abs(yc)<=ee));       
     if length(sel)==(2*ee)^2  
         lox=min(x(sel));
         hix=max(x(sel));
         loy=min(y(sel));
         hiy=max(y(sel));
            
             subx=xc(sel); subx = reshape(subx,2*ee,2*ee);
            suby=yc(sel);  suby = reshape(suby,2*ee,2*ee);   
            rotx=subx*cos(theta)+suby*sin(theta);
            roty=-subx*sin(theta)+suby*cos(theta);
            picout(loy:hiy,lox:hix)=picin(loy:hiy,lox:hix)+eccweight*exp(-((rotx/sig1).^2+(roty/sig2).^2));
     end
         
function nearpoints=get_near_points(x0,y0, r0, points)
    %this function returns  coordinates within a distance r0 from a point x0,y0 in a 'peaks'(x,y,I,) database
    %JacobKers 2012
    rall=((points(:,1)-x0).^2+(points(:,2)-y0).^2).^0.5;
    %sel=find(rall<r0);                
    nearpoints=points(rall<r0,:);



        
        