function points=Get_points(im,no)
%creates an array of points from an image
%Jacob, 1-6-07
	hold on;
	title('click points');
	points=[];
	n=0;
	for i=1:no
        [xi,yi,but] = ginput(1);
        plot(xi,yi,'ro')
        n = n+1;
        points(:,n) = [xi;yi];
	end