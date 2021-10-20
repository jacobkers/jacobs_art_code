function B010_Build_picture_from_blocks(dt,pg,ArtDesign,hh_canvas_lns,ww_canvas_lns,placelist,DB_props,IM_props,pixperlane,enhanceoption,initval) 
    %Build a picture based on picture list using only size&color info.
    %Since coordinates are in units of 'strip height', image is blown up
    %somehwat. Result is saved. JacobKers15  
      
    if nargin ~=0  %first build-up       
        %single-page, makes catname, save all inputs for this page:
        cat_outname_path=strcat(swap_path(initval.outpath), 'Catalogue_',initval.catalogue,'_made',dt,'\');
        if ~isfolder(cat_outname_path),mkdir(cat_outname_path); end
        cat_outname_mat=strcat('Cat_',initval.catalogue,'_page',num2str(pg,'%03.0f'));
        cat_outname_txt=strcat('Cat_',initval.catalogue);
        Np=1;
        start_page=pg;
        stop_page=pg;
    else % optional batch re-run, just needs a name
        %get_info
        cur_path=pwd; cd ..; addpath([pwd, '\tools']);
        cd ..; output_path=[pwd, '\matlab_art_output\2021_Verhalen\Output\'];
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
    
    %% place images
    [picno,~]=size(placelist);
   global_place_index_thispage=[];
    striplengths=DB_props.Lanes_to_cover.*IM_props.aspectratios;
    annot_imno=[];
    for imno=1:picno 
        annot_imno(imno)=imno;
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
        dirname=swap_path(char(IM_props.dirs(placed_idx)));
        Lanes_to_cover=DB_props.Lanes_to_cover(placed_idx);
        hpix_x=(picsize)/2;
        hpixy=(picsize_y)/2;
        xc=placelist(imno,2); 
        yc=placelist(imno,1);  
         
        loxb=round(blowup*(xc-hpix_x)+1)+line_halfwidth;
        hixb=round(blowup*(xc+hpix_x))-line_halfwidth    ;   
        loyb=round(blowup*(yc-hpixy)+1)+line_halfwidth;
        hiyb=round(blowup*(yc+hpixy))-line_halfwidth ;       
        
         DB_props_thisim=structAdapt(DB_props, placed_idx); 
         IM_props_thisim=structAdapt(IM_props, placed_idx); 
        
        switch initval.block_choice
            case 'tiles'
            outim=zeros(hiyb-loyb+1,hixb-loxb+1,3);
            outim(:,:,1)=outim(:,:,1)+IM_props_thisim.Red;
            outim(:,:,2)=outim(:,:,2)+IM_props_thisim.Green;
            outim(:,:,3)=outim(:,:,3)+IM_props_thisim.Blue;
                  
            case 'realpics'
            dir1=Check_enhanced_version(dirname,picname, initval);
            loadim=imread(strcat(dir1,'\',picname)); 
            [hh_im,ww_im,dd]=size(loadim);
            
            %collect info to define caption field
            if initval.annotate  
                %build annotation
                annot=buildAnnotation(imno,pgi,DB_props_thisim,IM_props_thisim);  %build caption text
                %add info to build graphics label
                extrainfo.type=IM_props_thisim.types;
                extrainfo.wasitsold=(strcmp(char(DB_props_thisim.Sold),'y'));               
                extrainfo.maxwidth=floor(ww_canvas_lns);  %in strip height units
                extrainfo.RGB=[IM_props_thisim.Red IM_props_thisim.Green IM_props_thisim.Blue];
                extrainfo.hasboxstory=IM_props_thisim.hasboxstory{1};
                extrainfo.truesize_cm=[DB_props_thisim.Height DB_props_thisim.Length];
                extrainfo.technique=char(DB_props_thisim.Technique);
                extrainfo.place=DB_props_thisim.Place;
                loadim= Build_CombiIm(annot,loadim,hh_im,Lanes_to_cover,extrainfo,initval);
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
        annotno=annot_imno(ii);
        show_idx=show_order(ii);    
        placed_idx=placed(show_idx);  
        cat_index=IM_props.cat_index(placed_idx);;
        artim=strcmp(IM_props.types(placed_idx),'A');
        if artim
            catline=Write_catalogue_line(annotno,DB_props,placed_idx);
            disp(catline);
        end
    end
    
    
    %% finalize the page with annotations etc---------------------------------------------
    [rr,cc,~]=size(totalim);   
    close all;
    
    % LEFT side
    
    

    %write pagelabel
    pagelabel=['Jacob Kerssemakers ',initval.versionname,' - Blad ',num2str(pgi)];
   
    labelposx=round(0.5*pixperlane);
    labelposy=rr-3*pixperlane/4;
    totalpic = insertText(totalpic,[labelposx, labelposy],...
                           pagelabel,...
       'FontSize',ceil(pixperlane/6), 'BoxOpacity',0.0);
   
   %write places on this page
    Places_text=Build_places_text(DB_props,placed);
    placesposx=round(0.5*pixperlane);;
    placesposy=rr-2*pixperlane/4;
    totalpic = insertText(totalpic,[placesposx, placesposy],...
                           Places_text,...
       'FontSize',ceil(pixperlane/6), 'BoxOpacity',0.0);
   
   %RIGHT side
    %write scalebar&legenda
    scalebar=Make_scalebar(pixperlane,1,10,100,10);
    [rs,cs,~]=size(scalebar);    
    
    scalebarx= cc-4*pixperlane;;    
    
    scalebary=rr-1*pixperlane/2;
    totalpic(scalebary:scalebary+rs-1, scalebarx:scalebarx+cs-1,:)=repmat(scalebar,1,1,3);
    totalpic = insertText(totalpic,[scalebarx, rr-3*pixperlane/4],...
                           '10 cm',...
       'FontSize',ceil(pixperlane/6), 'BoxOpacity',0.0);   
    totalpic = insertText(totalpic,[scalebarx+cs, scalebary],...
                           '1m',...
       'FontSize',ceil(pixperlane/6), 'BoxOpacity',0.0);
   
   
   
   
   %finalize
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
    
    
    