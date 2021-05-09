function outim= Build_CombiIm(no, artim,targetheight, stripunits,extrainfo,initval)
    %build combined number%artwork
    if nargin < 2
    artim=zeros(80,800,3); artim(:,:,3)=90;
    close all;
    stripunits=4;
    no=567; 
    targetheight=165;
    extrainfo.wasitsold=1;
    end
    
    artim=Scale_it_cat(artim,10E6,targetheight);  %scale it 
    [rA,cA, rgb2]=size(artim); 
    [labelim,~,~]=MakeNumberPicture(rA,cA,no,stripunits,'vertical','loadnumbers'); %dry run
    labelim=Scale_it_cat(labelim,10E6,targetheight);  %scale it           
    [rL,cL,~]=size(labelim);
    
    outim=zeros(rL,cL+cA,rgb2);
    for jj=1:3  %color
        if rgb2==3 
            outim(:,:,jj)=[labelim  squeeze(artim(:,:,jj))];           
        else %BW
            outim(:,:,jj)=[labelim  squeeze(artim(:,:))];
            
        end
        if extrainfo.wasitsold
                [rL,cL,~]=size(labelim);
                %outim(1:ceil(rL/10),ceil(cL*(1-1/10)):cL,2:3)=0;
                outim(1:3,cL-3:cL,2:3)=0;  %red dot 3x3 pix
        end
     end

if nargin<4
    imshow(outim);
    shading flat, colormap bone; axis equal ; axis tight; pause(0.3);
end

    
    