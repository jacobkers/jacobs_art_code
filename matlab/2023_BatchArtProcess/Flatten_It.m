function [flatim0, backim0]=Flatten_It(im00, flattening_order)
 %flatten 1D image (array) by its four corners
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
     chan_im=im00(:,:,di);     
     flatim=0*chan_im;
     back_im=get_edge_correction(chan_im,flattening_order);     
     flatim=chan_im-back_im;
     %limits
     flatim(flatim>255)=255;
     back_im(back_im>255)=255;     
     flatim0(:,:,di)=flatim;
     backim0(:,:,di)=back_im;    
 end
 
 im0= uint8(round(im00)); 
 flatim0 = uint8(round( flatim0 - 1)); 
 backim0 = uint8(round( backim0 - 1)); 
  if 0
      subplot(2,2,1); imshow(im0); shading flat; 
      subplot(2,2,2); imshow(backim0); shading flat; 
      subplot(2,2,3); imshow(flatim0); shading flat;
      pause(0.1);
      %subplot(2,2,4); plot(flatim,'k-');
      [~]=ginput(1);
  end
  
 
 