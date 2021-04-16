function outimage=Correct_rectangle
%Jacob Kerssemakers, 6 november 2005.
%This program corrects skewed pictures of drawings etc.

close all;
initval.inpath='D:\Jacob\_Home27feb06\Art\';
initval.outpath=initval.inpath;
initval.aspectratio=0, %120/80;  %vert/hor, if 0 then automatic estimate later on
initval.pixels=1200*800 ;        %if not zero, then taken

while 1>0
%main --------------------------
    [outname,im]=Get_file(initval);
    points=Get_cornerpoints(im);
    outim=Undeform(im, points, initval);
%-------------------------------

	figure;
	imshow(outim);
	title('Click inside if OK, left outside if repeat')
	[xi,yi,but] = ginput(1);
	if xi<0   
        close all;
        points=Get_cornerpoints(outim);
        outim=Undeform(outim, points, initval);
	end
	imshow(outim);
	imwrite(outim, outname, 'jpg');
	close all;
end

function outim=Undeform(im, points, initval);
%This function picks interpolated intensities from the original image to
%create a new one of the same original amount of pixels. The right aspect
%ratio is either given, or estimated from the cornerpoints.

%1) Set X.Y size, in pixels------------------
[sx,sy,rgb]=size(im);

Xrat=((points(1,3)-points(1,4))+(points(1,2)-points(1,1)))/2;
Yrat=((points(2,4)-points(2,1))+(points(2,3)-points(2,2)))/2;
if initval.aspectratio==0
    Rat=abs(Yrat/Xrat);   
else
    Rat=initval.aspectratio;
end

if initval.pixels>0
    pixels2=initval.pixels;
else
    pixels2=ceil(Xrat*Yrat);
end
Xsize=ceil((pixels2)^0.5/Rat)
Ysize=ceil(Rat*Xsize)
outred=zeros(Ysize,Xsize);
outgreen=zeros(Ysize,Xsize);
outblue=zeros(Ysize,Xsize);
outim=zeros(Ysize,Xsize,3);

%------------------------------

%2 Span a regular distribution of grid-points
%-------------------------------------------

[Leftgrid,Rightgrid]=Span_horizon_lines(points,Ysize);
plot(Leftgrid(:,1), Leftgrid(:,2));
plot(Rightgrid(:,1), Rightgrid(:,2));
for i=1:Ysize
    left=Leftgrid(i,:);
    right=Rightgrid(i,:);
    grid=ceil(Span_a_line([left' right'],Xsize));
    for j=1:Xsize
        outred(i,j)=im(grid(j,2), grid(j,1),1);
        outgreen(i,j)=im(grid(j,2), grid(j,1),2);
        outblue(i,j)=im(grid(j,2), grid(j,1),3);
    end
end
outim(:,:,1)=outred;
outim(:,:,2)=outgreen;
outim(:,:,3)=outblue;
%------------------------------------------




function [left,right]=Span_horizon_lines(points,N);
%this function creates N xy-points (including the edge-points) 
%distributed between the two edges. The points are corrected for shortening
%to the horizon.
left=zeros(N,2);
right=zeros(N,2);
%1) determine the shortening
xfar=points(1,2)-points(1,1)
xclose=points(1,3)-points(1,4)

sm=0;
for k=1:N
    sm=sm+xfar+(k-1)/N*(xclose-xfar);
end
A=N/sm;
kh=0;
for k=1:N
    dk=A*(xfar+(k-1)/N*(xclose-xfar))
    kh=kh+A*(xfar+(k-1)/N*(xclose-xfar)); %this number should vary between 0 and N
    left(k,1)=points(1,1)+(kh-1)/N*(points(1,4)-points(1,1));       %Xk
    left(k,2)=points(2,1)+(kh-1)/N*(points(2,4)-points(2,1));       %Yk
    right(k,1)=points(1,2)+(kh-1)/N*(points(1,3)-points(1,2));       %Xk
    right(k,2)=points(2,2)+(kh-1)/N*(points(2,3)-points(2,2));       %Yk
end

function gridpoints=Span_a_line(edgepoints,N);
%this function creates N xy-points (including the edge-points) equally
%distributed between the two edges
gridpoints=zeros(N,2);
for k=1:N
    gridpoints(k,1)=edgepoints(1,1)+(k-1)/N*(edgepoints(1,2)-edgepoints(1,1));       %Xk
    gridpoints(k,2)=edgepoints(2,1)+(k-1)/N*(edgepoints(2,2)-edgepoints(2,1));       %Yk
end
    
function [outname,im]=Get_file(initval) 
    cd(initval.inpath);
	[FileName,PathName] = uigetfile('*.jpg','Select the directory and file');
	cd(PathName);
    im=im2double(imread(FileName));
    lf=length(FileName);
    outname=strcat(FileName(1:lf-4),'_rect.jpg');
    initval.outpath=PathName;
    initval.inpath=PathName;
    disp(outname);
    
function points=Get_cornerpoints(im)
	imshow(im);
	hold on;
	title('click the corner points, start upper left');
	points=[];
	n=0;
	for i=1:4
        [xi,yi,but] = ginput(1);
        plot(xi,yi,'ro')
        n = n+1;
        points(:,n) = [xi;yi];
	end
	
