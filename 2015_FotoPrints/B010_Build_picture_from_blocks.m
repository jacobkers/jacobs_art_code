function B010_Build_picture_from_blocks(dt,pg,ArtDesign,hh_canvas_lns,ww_canvas_lns,placelist,DB_props,IM_props,pixperlane,enhanceoption,initval) 
    %Build a picture based on picture list using only size&color info.
    %Since coordinates are in units of 'strip height', image is blown up
    %somehwat. Result is saved. JacobKers15  
      
    if nargin ~=0  %first build-up       
        %single-page, makes catname, save all inputs for this page:
        cat_outname_path=strcat(initval.outpath, 'Catalogue_',initval.catalogue,'_made',dt,'\');
        if ~isfolder(cat_outname_path),mkdir(cat_outname_path); end
        cat_outname_mat=strcat('Cat_',initval.catalogue,'_page',num2str(pg,'%03.0f'));
        cat_outname_txt=strcat('Cat_',initval.catalogue);
        Np=1;
        start_page=pg;
        stop_page=pg;
    else % optional batch re-run, just needs a name
        %get_info
        cur_path=pwd; cd ..; addpath([pwd, '\tools']);
        cd ..; output_path=[pwd, '\matlab_art_output\2015_FotoPrints\Output\'];
        cd(output_path);
        cat_in_path=uigetdir('.mat', 'Load re-run dir');
        cat_outname_path=[cat_in_path '_rerun\'];
        if ~isfolder(cat_outname_path), mkdir(cat_outname_path); end
        cat_mat_path=strcat(cat_in_path, '\cat_mats\');
        cd(cat_in_path);
        txtnames=dir('Cat*.txt'); cat_outname_txt=txtnames(1).name;
        cd(cat_mat_path);
        pages=dir('*.mat');      
        start_page=1;
        stop_page=length(pages);
        cd (cur_path);
    end
    
    
    % start the diary
    clc;
    diary(strcat(cat_outname_path,cat_outname_txt,'.txt'));
    
    %% run pages
    global_i=0;
    for pgi=start_page:stop_page
    if nargin==0
       cat_outname_mat=pages(pgi).name(1:end-4);
       load([cat_mat_path, '\', cat_outname_mat '.mat']);       
        %add overruling settings here
         initval.block_choice='realpics'; 
         %initval.block_choice='tiles';
         %initval.quality='designrun';
         initval.quality='photoprint';
         pixperlane=300;
    end       
    %save all iputs, including possible overrules
    outname=strcat(cat_outname_mat);  
    cat_mat_save_path=strcat(cat_outname_path, '\cat_mats\');
     if ~isfolder(cat_mat_save_path),mkdir(cat_mat_save_path); end
    save([cat_mat_save_path cat_outname_mat],...
            'dt','ArtDesign','hh_canvas_lns','ww_canvas_lns','placelist','DB_props','IM_props',...
            'pixperlane','enhanceoption','initval');
    
    blowup=pixperlane;
    ImageInLanes_to_cover=hh_canvas_lns;
    totalpic=ones(round(blowup*hh_canvas_lns),round(blowup*ww_canvas_lns),3)+1;  
    [hh_canvas_px,ww_canvas_px]=size(totalpic);
    for CL=1:3,totalpic(:,:,CL)=ArtDesign.BackGroundColor(CL); end
    
    if ArtDesign.add_lines
        line_halfwidth=max([1 round(blowup/500)]);   %linewidth 3pt
        line_halfwidth=1;   %linewidth 3pt
        for stripno=1:hh_canvas_lns-1;
            %colorcode=(hh-0.5*stripno);
            colorcode=hh_canvas_lns;
            rowrange=pixperlane+(stripno-1)*pixperlane-line_halfwidth:pixperlane+(stripno-1)*pixperlane+line_halfwidth;  
            totalpic(rowrange,:,1)=round(1*(colorcode/hh_canvas_lns));
            totalpic(rowrange,:,2)=round(1*(colorcode/hh_canvas_lns));
            totalpic(rowrange,:,3)=round(1*(colorcode/hh_canvas_lns));
            %totalpic(rowrange,:)=round(255*(imno)/hh);
        end
    else
        line_halfwidth=0;
    end
    
    %% place imags
    [picno,~]=size(placelist);
   global_place_index_thispage=[];
    striplengths=DB_props.Lanes_to_cover.*IM_props.aspectratios;
    for imno=1:picno 
        global_i=global_i+1;
        global_place_index_thispage(imno)=global_i;  %for re-use below
        placed_idx=placelist(imno,3);  
        %cat_index=IM_props.cat_index(placed_idx);
        %cat_index=global_i;
        cat_index=DB_props.FileIndex(placed_idx);  %absolute count
        
       
        picsize=min([floor(ww_canvas_lns) striplengths(placed_idx)]);
        %note the max crop
        %picsize=striplengths(placed_idx);
        
        picsize_y=DB_props.Lanes_to_cover(placed_idx);  
        picname=char(IM_props.names(placed_idx)); 
        dirname=char(IM_props.dirs(placed_idx));
        Lanes_to_cover=DB_props.Lanes_to_cover(placed_idx);
        hpix_x=(picsize)/2;
        hpixy=(picsize_y)/2;
        xc=placelist(imno,2); 
        yc=placelist(imno,1);  
         
        loxb=round(blowup*(xc-hpix_x)+1)+line_halfwidth;
        hixb=round(blowup*(xc+hpix_x))-line_halfwidth    ;   
        loyb=round(blowup*(yc-hpixy)+1)+line_halfwidth;
        hiyb=round(blowup*(yc+hpixy))-line_halfwidth ;       
        
        
        switch initval.block_choice
            case 'tiles'
            outim=zeros(hiyb-loyb+1,hixb-loxb+1,3);
            outim(:,:,1)=outim(:,:,1)+IM_props.Red(placed_idx);
            outim(:,:,2)=outim(:,:,2)+IM_props.Green(placed_idx);
            outim(:,:,3)=outim(:,:,3)+IM_props.Blue(placed_idx);
                  
            case 'realpics'
            dir1=Check_enhanced_version(dirname,picname, initval);
            loadim=imread(strcat(dir1,'\',picname)); 
            [hh_im,ww_im,dd]=size(loadim);
            
            %DBinfo
            DB_props_thisim.Type=DB_props.Type(placed_idx);
            DB_props_thisim.Technique=DB_props.Technique(placed_idx);
            DB_props_thisim.Material=DB_props.Material(placed_idx);
            
            
           
            if initval.use_numbers                           
                extrainfo.wasitsold=(strcmp(char(DB_props.Sold(placed_idx)),'y'));               
                extrainfo.maxwidth=floor(ww_canvas_lns);  %in strip height units
                extrainfo.RGB=[IM_props.Red(placed_idx) IM_props.Green(placed_idx) IM_props.Blue(placed_idx)];
                
                loadim= Build_CombiIm(imno,loadim,hh_im,Lanes_to_cover,extrainfo);
            end

            loadim=Deform_it(loadim,hixb-loxb+1,hiyb-loyb+1);          
            loadim=double(loadim)+1; 
            [~,~,dd]=size(loadim);   
            if dd==1
                outim=repmat(loadim,[1,1,3]);
            else
                outim=loadim;
            end      
        end  
  
        totalpic(loyb:hiyb,loxb:hixb,1)=outim(:,:,1); 
        totalpic(loyb:hiyb,loxb:hixb,2)=outim(:,:,2);
        totalpic(loyb:hiyb,loxb:hixb,3)=outim(:,:,3); 
        totalim = uint8(round(totalpic - 1));
        
        if (mod(imno-1,40)==0)&(blowup<101)
            figure(2); imshow(totalim); axis equal
            title(num2str(pgi));
            pause(0.1);
        end        
    end  
    
    %% write to diary
    %sort by placed cat indices per page
    %clc;
    if ~isempty(placelist)
    placed=placelist(:,3);
    [~,show_order]=sort(IM_props.cat_index(placed));
    disp(['page' blanks(1) num2str(pgi)]);
    for ii=1:picno
        show_idx=show_order(ii);    
        placed_idx=placed(show_idx);  
        %cat_index=IM_props.cat_index(placed_idx);
        cat_index=DB_props.FileIndex(placed_idx);  %absolute count
        %cat_index=global_place_index_thispage(ii);
        artim=DB_props.FileIndex(placed_idx)~=0;
        if artim
            catline=Write_catalogue_line(cat_index,DB_props,placed_idx);
            disp(catline);
        end
    end
    
    [rr,cc,~]=size(totalim);   
    close all;
    totalpic = insertText(totalpic,[cc-pixperlane rr-3*pixperlane/4],...
                           [num2str(pgi)],...
       'FontSize',ceil(pixperlane/3), 'BoxOpacity',0.0);
    totalim = uint8(round(totalpic - 1));    
    figure(2);   imshow(totalim); axis equal
    switch initval.quality
        case 'designrun',             
            saveas(gcf, [cat_outname_path outname, '.jpg'], 'jpg'); 
        case 'photoprint'
            imwrite(totalim, [cat_outname_path outname, '.jpg'], 'jpg'); 
    end
    end
    end
    
    diary off;
    