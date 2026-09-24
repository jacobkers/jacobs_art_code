function [flatim0,backim0]=Flatten_It_fourCorners(im00);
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
     inp='C:\Users\jkerssemakers\Dropbox\JK_Art_recent\2021_ArtDataBaseWebsite\Examples\';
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
 [XX,YY]=meshgrid(1:cc,1:rr);

 style='corner-pie' ; 
 style='cornersquares';
 for di=1:dd
     im=im00(:,:,di);
     flatim=0*im;
 
 %%make a four-corner based plane 
 switch style
     case 'cornersquares'
         %approach 1: assume far corners are white
         squ=4;
         LT=mean(mean(im(end-squ:end,1:squ)));
         RT=mean(mean(im(end-squ:end,end-squ:end)));
         LB=mean(mean(im(1:squ,1:squ)));
         RB=mean(mean(im(1:squ,end-squ:end)));
     case 'corner-pie'
        %find values near corner
        cornervals=zeros(2,2);
        radius=min([rr cc])/4;
        [XXi,YYi]=meshgrid([1 cc],[1 rr]);
        %divide the image in near-equal parts

        %% some pre-cooking
        %remove 'ink'
        midval=(max(im(:))+min(im(:)))/2;
        im(im<midval)=NaN; 
        %find white
        [flag,~]=prf_outlier_flag(-im(:),2.5,0.7,'positive',0);
        [paperhist,binz]=hist(im(flag==1),50);
        [~,idx1]=max(paperhist); 
        papertone=binz(idx1);
        inkpixels=find(flag==0);
        im(inkpixels)=NaN;
        %get 'paper values'' near corner
        for ii = 1:2           
            for jj = 1:2            
            RR=((XX-XXi(ii,jj)).^2+(YY-YYi(ii,jj)).^2).^0.5;
            sel=find(RR<radius);
            medsqu=nanmedian(im(sel));
            cornervals(ii,jj)=medsqu;
            end
        end
        LT=cornervals(1,1);
        LB=cornervals(2,1);
        RT=cornervals(1,2);
        RB=cornervals(2,2);
        dum=1;
 end
 
 
 
 %setup four corners
 SquXX=repmat([1 cc],2,1);
 SquYY=repmat([1 rr]',1,2);
 SquZZ=[[LB RB];[LT RT]];
 
 backim=interp2(SquXX,SquYY,SquZZ,XX,YY);
 %flatim=im-backim+median(SquZZ(:));
 flatim=im-backim+median(SquZZ(:));
 flatim0(:,:,di)=flatim;
 backim0(:,:,di)=backim;

 end
 flatim0(flatim0>255)=255;
 

  if nargin<1
      subplot(2,2,1); imshow(im0); shading flat; colormap hot; axis equal
      subplot(2,2,2); imshow(backim0); shading flat; colormap hot; axis equal
      subplot(2,2,3); imshow(flatim0); shading flat; colormap hot; axis equal
      pause(0.1);
      %subplot(2,2,4); plot(flatim,'k-');
  end
  if save_it
  im0= uint8(round(im00 - 1)); 
  flatim0 = uint8(round( flatim0 - 1)); 
  backim0 = uint8(round( backim0 - 1)); 
  otn=strcat(inp,FileName(1:end-4),'_flattened.jpg');
  imwrite(flatim0,otn, 'jpg');   
  end
 
 