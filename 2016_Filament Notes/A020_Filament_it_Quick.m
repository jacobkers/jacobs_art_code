function fr1=A020_Filament_it_Quick(points,fr,initval);
%Build a 'filament' image from a collection of detected points; 
%This is done by point for point:
%1) select a cluster of nearby points; calculate 2D moment direction & COM
%position
%2) by adding a elliptical Gaussian spot according to location and
%direction
%3 All Gaussians added yields a smooth pattern enhancing filaments



if nargin<3;  %TEST MODE   
    tic
    initval.impth='D:\jkerssemakers\My Documents\JK Art Recent\2016_09 Notes\Images\';
    initval.filamentimagepth=strcat(initval.impth,'Filaments\');
    initval.imname='IMAG6261.jpg';
    initval.GaussLongAxis=20;
    initval.GaussShortAxis=initval.GaussLongAxis/2;
    initval.GaussSearchRadius=2*initval.GaussLongAxis;
    initval.GaussSkipRadius=initval.GaussLongAxis/4;
    initval.weighpointsbyintensity=0;    
    imsz=500;
    pts=1000;
    fr=ones(imsz,imsz);
    x=linspace(10,imsz-10,pts)';
    y=imsz/2*(1+0.25*rand(pts,1))+imsz/3*sin(x/imsz*2*pi);
    I=rand(pts,1);
    points=[x y I];
end

    ls=length(points);
    [r,c]=size(fr);
    fr1=0*fr;
    [xfr,yfr]=meshgrid(1:c,1:r);                   
     %-----------------------------------
    stopit=0;
    counter=0;
    PointsLeft=points;
    while ~stopit
    counter=counter+1 ;
    PointsLeftNumber=length(PointsLeft);
    if mod(counter,100)==0, 
        disp('PointsLeftNumber'), disp(PointsLeftNumber); 
        disp('last nearpoints'), disp(length(nearpoints));
    end
    stopit=(PointsLeftNumber<2);
       if stopit  %end of session 
           toc
            outname=strcat(initval.imname(1:end-4),'Filament',num2str(counter,'% 5.0f'),'.jpg');
            imout=double((fr1));
            imout=255-(imout-min(imout(:))/range(imout(:)))*125;
            imout=uint8((imout)-1);
            imwrite(imout,strcat(initval.filamentimagepth,outname)); 
            pause(0.2);
           tic
       else
       x0=PointsLeft(1,1); y0=PointsLeft(1,2); 
       r0=initval.GaussSearchRadius;  
       r1=initval.GaussSkipRadius;
       [nearpoints,~,PointsLeft]=get_near_points(x0,y0, r0,r1, PointsLeft);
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

           sig1=initval.GaussLongAxis;
           sig2=initval.GaussShortAxis;
           
           eccweight=ecc.^8;
           if ecc>0.3  %linear feature
                fr1=add_ellipsoid_gaussian(fr1,xfr,yfr,xm,ym,theta,eccweight,sig1,sig2,initval);
           end
       end
       end
    end
    
    
    if nargin<3;  %TEST MODE
        close all;
        pcolor(fr1); shading flat; colormap hot, hold on;
        plot(points(:,1),points(:,2),'w*', 'MarkerSize',2);
        title('''JK2D IM Filament it'' DEMO RESULT');
        fr1=1;
    end
    toc
    fr1=fr1';
    
    
        
function picout=add_ellipsoid_gaussian(picin,x,y,x0,y0,thetadeg,eccweight,sig1,sig2,initval);
%Add a elliptical spot unless no eccentricity
picout=picin;
    theta=thetadeg*pi/180;
    [r,c]=size(picin);
    xc=x-x0;
    yc=y-y0;
    %select a square of local coordinates
    ee=initval.GaussLongAxis;
    sel=find((abs(xc)<=ee)&...
             (abs(yc)<=ee));       
     if length(sel)==(2*ee)^2 %this avoids edges 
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
         
function [nearpoints,farpoints,keeppoints]=get_near_points(x0,y0, r0, r1, points)
    %this function returns  coordinates within a distance r0 from a point x0,y0 in a 'peaks'(x,y,I,) database
    %JacobKers 2016
    rall=((points(:,1)-x0).^2+(points(:,2)-y0).^2).^0.5;
    %sel=find(rall<r0);                
    nearpoints=points(rall<r0,:);
    farpoints=points(rall>r0,:);
    keeppoints=points(rall>r1,:);



        
        