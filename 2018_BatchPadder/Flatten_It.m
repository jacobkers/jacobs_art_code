function flatim0=Flatten_It(im00)
 %flatten 1D image (array) by its four corners
 
 save_it=0;
 if nargin<1
     close all;
     if 0    
     cols=200; rows=100;
     slopeH=linspace(100,200,cols);
     slopeV=(linspace(100,200,rows))';
     im00=repmat(slopeV,1,cols)+repmat(slopeH,rows,1);
     FileName='Test.jpg';
     else
     curp=pwd;
     inp='C:\Users\jkerssemakers\Dropbox\jaap en jacob\2020 Zutphen\Boekje\Werken_Jacob_losseschetsjes\';
     cd(inp)
     [FileName,PathName]=uigetfile('*.jpg', 'load the file');
     inp=[PathName,'\'];
     cd(curp);
     %FileName='IJsselbrug_ori.jpg';
     im00=double(imread(strcat(inp,FileName)));
     end
 end
 [rr,cc,dd]=size(im00);
 flatim0=0*im00;
 backim0=0*im00;
 
 for di=1:dd
     im=im00(:,:,di);
     flatim=0*im;
 squ=4;
 
 %%make a four-corner based plane
 [XX,YY]=meshgrid(1:cc,1:rr);
 LT=mean(mean(im(end-squ:end,1:squ)));
 RT=mean(mean(im(end-squ:end,end-squ:end)));
 LB=mean(mean(im(1:squ,1:squ)));
 RB=mean(mean(im(1:squ,end-squ:end)));
 SquXX=repmat([1 cc],2,1);
 SquYY=repmat([1 rr]',1,2);
 SquZZ=[[LB RB];[LT RT]];
 
 backim=interp2(SquXX,SquYY,SquZZ,XX,YY);
 flatim=im-backim+median(SquZZ(:));
 flatim0(:,:,di)=flatim;
 backim0(:,:,di)=backim;

 end
 
 
 %flatim0=Enhance_it(flatim0,rr/2,cc/2,rr,cc,'MaxContrast');
 flatim0=Enhance_it(flatim0,rr/2,cc/2,rr,cc,'WhiteEdges');
 flatim0=Enhance_it(flatim0,rr/2,cc/2,rr,cc,'MaxContrast');
 flatim0=Enhance_it(flatim0,rr/2,cc/2,rr,cc,'BrightEdges');
 flatim0(flatim0>255)=255;
 
  im0= uint8(round(im00 - 1)); 
  flatim0 = uint8(round( flatim0 - 1)); 
  backim0 = uint8(round( backim0 - 1)); 
  if nargin<1
      subplot(2,2,1); imshow(im0); shading flat; colormap hot; axis equal
      subplot(2,2,2); imshow(backim0); shading flat; colormap hot; axis equal
      subplot(2,2,3); imshow(flatim0); shading flat; colormap hot; axis equal
      pause(0.1);
      %subplot(2,2,4); plot(flatim,'k-');
  end
  if save_it
  otn=strcat(inp,FileName(1:end-4),'_flattened.jpg');
  imwrite(flatim0,otn, 'jpg');   
  end
 
 