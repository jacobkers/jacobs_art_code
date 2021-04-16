function outim=Resize_ManualSelect(initval);
%This function allows to select and open an image, and to perform actions with it
initval	
but=1;
while but==1
        [FileName,PathName,im]=Get_file(initval);
        outim=Scale_it(im,initval);
        [h,w,d]=size(outim);
        lf=length(FileName);
        hi=int2str(h);
        wi=int2str(w);
        outname=strcat(FileName(1:lf-4),'h',hi,'w',wi,'.jpg');
        disp(outname);
	    %plot the figure; accept&continue----------------------
        figure;
		imagesc(outim);
		title('Click: left=CONT, right=STOP')
		[xi,yi,but] = ginput(1)
        imwrite(outim, outname, 'jpg')
        close all; 
	%--------------------------------------------------------------    
	end

    