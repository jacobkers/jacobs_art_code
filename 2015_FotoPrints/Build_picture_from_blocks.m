function outim=Build_picture_from_blocks(ArtDesign,OutFileName,hh,ww,placelist,imstoplace,option,pixperlane,enhanceoption,runtype,initval) 
    %Build a picture based on picture list using only size&color info.
    %Since coordinates are in units of 'strip height', image is blown up
    %somehwat. Result is saved. JacobKers15    
    blowup=pixperlane;
    ImageInLanes=hh;
    totalpic=ones(round(blowup*hh),round(blowup*ww),3)+1; 
    
    for CL=1:3,totalpic(:,:,CL)=ArtDesign.BackGroundColor(CL); end
    
    if ArtDesign.add_lines
        line_halfwidth=max([1 round(blowup/30)]);   %linewidth
        for ii=2:hh-1;
            rowrange=pixperlane+(ii-1)*pixperlane-line_halfwidth:pixperlane+(ii-1)*pixperlane+line_halfwidth;
            totalpic(rowrange,:)=round(255*((hh-ii)/hh));
        end
    else
        line_halfwidth=0;
    end
    
    [picno,~]=size(placelist);
    striplengths=imstoplace.lanes.*imstoplace.aspectratios;
    for ii=1:picno       
        placed_idx=placelist(ii,3);        
        picsize=striplengths(placed_idx);
        picsize_y=imstoplace.lanes(placed_idx);  
        picname=char(imstoplace.names(placed_idx)); 
        hpix=(picsize)/2;
        hpixy=(picsize_y)/2;
        xc=placelist(ii,2); 
        yc=placelist(ii,1);  
         
        loxb=round(blowup*(xc-hpix)+1)+line_halfwidth;
        hixb=round(blowup*(xc+hpix))-line_halfwidth    ;   
        loyb=round(blowup*(yc-hpixy)+1)+line_halfwidth;
        hiyb=round(blowup*(yc+hpixy))-line_halfwidth ;       
        
        
        switch option
            case 'tiles'
            outim=zeros(hiyb-loyb+1,hixb-loxb+1,3);
            outim(:,:,1)=outim(:,:,1)+imstoplace.Red(placed_idx);
            outim(:,:,2)=outim(:,:,2)+imstoplace.Green(placed_idx);
            outim(:,:,3)=outim(:,:,3)+imstoplace.Blue(placed_idx);
                  
            case 'realpics'
            pth=initval.inpath;  
            loadim=imread(strcat(pth,picname)); 
            loadim=Deform_it(loadim,hixb-loxb+1,hiyb-loyb+1);          
            loadim=double(loadim)+1; 
            [rr,cc,dd]=size(loadim);   
            if dd==1;
                outim=repmat(loadim,[1,1,3]);
            else
                outim=loadim;
            end      
        end  
        outim=Enhance_it(outim,xc,yc,hh,ww,enhanceoption);
        
        totalpic(loyb:hiyb,loxb:hixb,1)=outim(:,:,1); 
        totalpic(loyb:hiyb,loxb:hixb,2)=outim(:,:,2);
        totalpic(loyb:hiyb,loxb:hixb,3)=outim(:,:,3); 
        totalim = uint8(round(totalpic - 1));
        
        if (mod(ii-1,40)==0)&(blowup<101)
            figure(2); imshow(totalim); axis equal
            title(num2str(picno-ii+1));
            pause(0.1);
        end
    %[~]=ginput(1);
    end
    
    
    totalim = uint8(round(totalpic - 1));
    outpath=ArtDesign.outpath;
    nm=strcat(outpath,OutFileName,'.jpg');

    
    figure(2);
    switch runtype
        case 'designrun',  
            subplot(1,2,1); 
            filnme=OutFileName; sel=strfind(filnme,'_');filnme(sel)='-';
            plot(100,100); hold on; plot(0,0);
            axis off; axis equal
            title(char(strcat('File',filnme)));
            text(10,90,ArtDesign.Type);
            text(20,80,strcat('Images placed ',num2str(ArtDesign.PlacedImages)));
            text(20,75,strcat('Nmulti ',num2str(ArtDesign.Nmulti)));
            text(20,70,strcat('Npano ',num2str(ArtDesign.Npano)));
            text(20,65,strcat('Nsmall ',num2str(ArtDesign.Nfillers)));
            text(20,60,strcat('MSkips ',num2str(ArtDesign.MSkips)));
            text(20,55,strcat('PSkips ',num2str(ArtDesign.PSkips)));
            text(20,50,strcat('FSkips ',num2str(ArtDesign.FSkips)));
            text(20,45,strcat('Aspect Ratio ',num2str(ArtDesign.AspectRatioImage)));
            text(20,40,strcat('Fill Fraction ',num2str(ArtDesign.ImageFillFraction)));
            text(20,35,strcat('Background Red ',num2str(ArtDesign.BackGroundColor(1))));
            text(20,30,strcat('Background Green ',num2str(ArtDesign.BackGroundColor(2))));
            text(20,25,strcat('Background Blue ',num2str(ArtDesign.BackGroundColor(3))));
            text(20,20,strcat('LanesPerImage ',num2str(ceil(ImageInLanes))));
            pause(0.2);
            subplot(1,2,2); imshow(totalim); axis equal
            saveas(gcf, nm, 'jpg'); 
        case 'photoprint'
            imshow(totalim); axis equal
            imwrite(totalim, nm, 'jpg'); 
    end

    save(strcat(outpath,OutFileName,'.mat'), 'hh','ww','placelist','imstoplace','option');
    