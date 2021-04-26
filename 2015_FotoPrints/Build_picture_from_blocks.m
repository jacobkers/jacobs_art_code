function outim=Build_picture_from_blocks(dt,pg,ArtDesign,hh,ww,placelist,DB_props,IM_props,option,pixperlane,enhanceoption,runtype,initval) 
    %Build a picture based on picture list using only size&color info.
    %Since coordinates are in units of 'strip height', image is blown up
    %somehwat. Result is saved. JacobKers15  
    
    cat_dir_outname=strcat(initval.outpath, 'Catalogue_',initval.catalogue,'_made',dt,'\');
    if ~isfolder(cat_dir_outname),mkdir(cat_dir_outname); end
    cat_outname=strcat('Cat_',initval.catalogue,'_page',num2str(pg,'%03.0f'));
    
    blowup=pixperlane;
    ImageInlanes_to_cover=hh;
    totalpic=ones(round(blowup*hh),round(blowup*ww),3)+1;     
    for CL=1:3,totalpic(:,:,CL)=ArtDesign.BackGroundColor(CL); end
    
    if ArtDesign.add_lines
        line_halfwidth=max([1 round(blowup/40)]);   %linewidth 3pt
        for stripno=1:hh-1;
            %colorcode=(hh-0.5*stripno);
            colorcode=hh;
            rowrange=pixperlane+(stripno-1)*pixperlane-line_halfwidth:pixperlane+(stripno-1)*pixperlane+line_halfwidth;
            totalpic(rowrange,:,1)=round(200*(colorcode/hh));
            totalpic(rowrange,:,2)=round(200*(colorcode/hh));
            totalpic(rowrange,:,3)=round(255*(colorcode/hh));
            %totalpic(rowrange,:)=round(255*(imno)/hh);
        end
    else
        line_halfwidth=0;
    end
    
    %% place imags
    [picno,~]=size(placelist);
    striplengths=DB_props.lanes_to_cover.*IM_props.aspectratios;
    for imno=1:picno         
        placed_idx=placelist(imno,3);  
        cat_index=IM_props.cat_index(placed_idx);
        picsize=striplengths(placed_idx);
        picsize_y=DB_props.lanes_to_cover(placed_idx);  
        picname=char(IM_props.names(placed_idx)); 
        lanes_to_cover=DB_props.lanes_to_cover(placed_idx);
        hpix=(picsize)/2;
        hpixy=(picsize_y)/2;
        xc=placelist(imno,2); 
        yc=placelist(imno,1);  
         
        loxb=round(blowup*(xc-hpix)+1)+line_halfwidth;
        hixb=round(blowup*(xc+hpix))-line_halfwidth    ;   
        loyb=round(blowup*(yc-hpixy)+1)+line_halfwidth;
        hiyb=round(blowup*(yc+hpixy))-line_halfwidth ;       
        
        
        switch option
            case 'tiles'
            outim=zeros(hiyb-loyb+1,hixb-loxb+1,3);
            outim(:,:,1)=outim(:,:,1)+IM_props.Red(placed_idx);
            outim(:,:,2)=outim(:,:,2)+IM_props.Green(placed_idx);
            outim(:,:,3)=outim(:,:,3)+IM_props.Blue(placed_idx);
                  
            case 'realpics'
            pth=initval.inpath;  
            loadim=imread(strcat(pth,picname)); 
            if initval.use_numbers
                [hh,ww,dd]=size(loadim);
                extrainfo.wasitsold=(strcmp(char(DB_props.Sold(placed_idx)),'y'));
                loadim= Build_CombiIm(cat_index,loadim,hh,lanes_to_cover,extrainfo,initval);
            end

            loadim=Deform_it(loadim,hixb-loxb+1,hiyb-loyb+1);          
            loadim=double(loadim)+1; 
            [rr,cc,dd]=size(loadim);   
            if dd==1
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
        
        if (mod(imno-1,40)==0)&(blowup<101)
            figure(2); imshow(totalim); axis equal
            title(num2str(pg));
            pause(0.1);
        end
        
    end    
    %% set up diary
    %sort by placed cat indices per page
    clc;

    diary(strcat(cat_dir_outname,cat_outname, runtype ,'.txt'));
    placed=placelist(:,3);
    
    [~,show_order]=sort(IM_props.cat_index(placed));    
    for ii=1:picno
        show_idx=show_order(ii);    
        placed_idx=placed(show_idx);  
        cat_index=IM_props.cat_index(placed_idx);
        catline=Write_catalogue_line(cat_index,DB_props,placed_idx);
        disp(catline);
        dum=1;
    end
    diary off;
    dum=1;
    
    totalim = uint8(round(totalpic - 1));
    outname=strcat(cat_outname,runtype);   
    figure(2);
    switch runtype
        case 'designrun',  
            imshow(totalim); axis equal
            saveas(gcf, [cat_dir_outname outname, '.jpg'], 'jpg'); 
        case 'photoprint'
            imshow(totalim); axis equal
            imwrite(totalim, [cat_dir_outname outname, '.jpg'], 'jpg'); 
    end
    save([cat_dir_outname outname,'.mat'], 'pg','hh','ww','placelist','IM_props','option','initval','DB_props');
    