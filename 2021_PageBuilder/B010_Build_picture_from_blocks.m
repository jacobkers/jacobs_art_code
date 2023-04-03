function cat_outname_path=B010_Build_picture_from_blocks(dt,pg,artdesign,hh_canvas_lns,ww_canvas_lns,placelist,DB_props,IM_field, IM_props,enhanceoption,initval) 
    %Build a picture based on picture list using only size&color info.
    %Since coordinates are in units of 'strip height', image is blown up
    %somehwat. Result is saved. JacobKers15  
    showit=0;
    if nargin ~=0  %first build-up       
        %single-page, makes catname, save all inputs for this page:
        cat_outname_path=strcat(swap_path(initval.outpath), 'Catalogue_',initval.cataloguename,'_made',dt,'\');
        if ~isfolder(cat_outname_path),mkdir(cat_outname_path); end
        cat_outname_mat=strcat('Jacob_Kers_Cat_',initval.cataloguename,'_page',num2str(pg,'%03.0f'));
        cat_outname_txt=strcat('Jacob_Kers_Cat_',initval.cataloguename);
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
             artdesign.pixperlane=300;
        end       
        %save all iputs, including possible overrules  
        cat_mat_save_path=strcat(cat_outname_path, '\cat_mats\');
         if ~isfolder(cat_mat_save_path),mkdir(cat_mat_save_path); end
        save([cat_mat_save_path cat_outname_mat],...
                'dt','artdesign','hh_canvas_lns','ww_canvas_lns','placelist','DB_props',...
                'IM_props','IM_field',...
                'enhanceoption','initval');


        %% Set up the canvas
        blowup=artdesign.pixperlane;
        hh_cv=round(blowup*hh_canvas_lns);
        ww_cv=round(blowup*ww_canvas_lns);
        switch 1
            case 1 %white canvas, no restrictions, add color
                canvas=ones(hh_cv,ww_cv,3)+1; 
                for CL=1:3,canvas(:,:,CL)=artdesign.BackGroundColor(CL); end
            case 2 %pre-patterned
                canvas=load_and_tune_canvas(hh_cv,ww_cv,initval);
        end


        %% add  delineation
        if artdesign.add_lines
            line_halfwidth=max([1 round(blowup/500)]);   %linewidth 3pt
            line_halfwidth=1;   %linewidth 3pt
            for stripno=1:hh_canvas_lns-1;
                %colorcode=(hh-0.5*stripno);
                colorcode=hh_canvas_lns;
                rowrange=artdesign.pixperlane+(stripno-1)*artdesign.pixperlane-line_halfwidth:artdesign.pixperlane+(stripno-1)*artdesign.pixperlane+line_halfwidth;  
                canvas(rowrange,:,1)=round(1*(colorcode/hh_canvas_lns));
                canvas(rowrange,:,2)=round(1*(colorcode/hh_canvas_lns));
                canvas(rowrange,:,3)=round(1*(colorcode/hh_canvas_lns));
                %totalpic(rowrange,:)=round(255*(imno)/hh);
            end
        else
            line_halfwidth=0;
        end

       %% place images
        [picno,~]=size(placelist);
       global_place_index_thispage=[];
       striplengths=DB_props.Lanes_to_cover.*IM_field.aspectratios;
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
             IM_field_thisim=structAdapt(IM_field, placed_idx); 

            switch initval.artdesign.block_choice
                case 'tiles'
                outim=zeros(hiyb-loyb+1,hixb-loxb+1,3);
                outim(:,:,1)=outim(:,:,1)+IM_props_thisim.Red;
                outim(:,:,2)=outim(:,:,2)+IM_props_thisim.Green;
                outim(:,:,3)=outim(:,:,3)+IM_props_thisim.Blue;

                case 'realpics'
                dir1=Check_enhanced_version(dirname,picname, initval);
                load_im=imread(strcat(dir1,'\',picname)); 
                [hh_im,ww_im,dd]=size(load_im);

                %collect info to define caption field
                if initval.artdesign.annotate
                    %build annotation
                    annot_text=buildAnnotation(imno,pgi,DB_props_thisim,IM_field_thisim,IM_props_thisim);  %build caption text                
                    paste_im= Build_CombiIm(annot_text,load_im,artdesign.pixperlane,ww_canvas_lns,DB_props_thisim,IM_field_thisim,IM_props_thisim,initval);
                else
                    paste_im=art_im;
                end

                paste_im=Deform_it(paste_im,hixb-loxb+1,hiyb-loyb+1);          
                paste_im=double(paste_im)+1; 
                [~,~,dd]=size(paste_im);   
                if dd==1
                    outim=repmat(paste_im,[1,1,3]);  %stack it??
                else
                    outim=paste_im;
                end      
            end  

            canvas(loyb:hiyb,loxb:hixb,1)=outim(:,:,1); 
            canvas(loyb:hiyb,loxb:hixb,2)=outim(:,:,2);
            canvas(loyb:hiyb,loxb:hixb,3)=outim(:,:,3); 
            totalim = uint8(round(canvas - 1));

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
             stories_text_and_color_label=Build_storycolors(IM_field,DB_props,IM_props, placed,ceil(artdesign.pixperlane/7),initval);    
             [rs,cs,~]=size(stories_text_and_color_label);   
                switch 3
                    case 1 %add color chapters bottom right
                        labelx= ceil(cc-cs-0.5*artdesign.pixperlane);    
                        labely=ceil(rr-rs-0.75*artdesign.pixperlane/2);
                    case 2
                        labelx=round(0.5*artdesign.pixperlane)  
                        labely=ceil(0.75*artdesign.pixperlane);
                    case 3
                        labelx=ceil(0.1*artdesign.pixperlane);  
                        labely=ceil(rr-rs-0.5*artdesign.pixperlane);       
                end
               
            
            %write pagelabel, colorbar & places bottom left
            L_fnt=ceil(artdesign.pixperlane/10);
            Places_text=Build_places_text(DB_props,placed);
            pagelabel=['Jacob Kerssemakers ',initval.versionname,' - Blad ',num2str(pgi)];   
              
            labelposx=round(0.1*artdesign.pixperlane);
            labelposy=rr-3.5*artdesign.pixperlane/4;
            
            if artdesign.add_colorcoding               
                %catalogus page label:
                canvas = insertText(canvas,[labelposx, labelposy],...
                                   pagelabel, 'FontSize',L_fnt, 'BoxOpacity',0.0);
                % color bar:
                for pl=1:3
                    canvas(labely:labely+rs-1, labelx:labelx+cs-1,pl)=stories_text_and_color_label(:,:,pl);
                end  
                %places:
                canvas = insertText(canvas,[labelposx+cs+0.1*L_fnt, labelposy+2.1*L_fnt],...
                                   [ '--  ', Places_text], 'FontSize',L_fnt, 'BoxOpacity',0.0);
            else %no context, just places:
                fulltextlabel=[pagelabel , ': ', Places_text]; 
                canvas = insertText(canvas,[labelposx, labelposy],...
                                   fulltextlabel, 'FontSize',L_fnt, 'BoxOpacity',0.0);
            end
           %RIGHT side
            %write scalebar&legenda
            if initval.artdesign.add_scalebar
                scalebar=Make_scalebar(artdesign.pixperlane,1,10,100,10);
                [rs,cs,~]=size(scalebar);   
                scalebarx= cc-4*artdesign.pixperlane;;    
                scalebary=rr-1*artdesign.pixperlane/2;
                canvas(scalebary:scalebary+rs-1, scalebarx:scalebarx+cs-1,:)=repmat(scalebar,1,1,3);
                canvas = insertText(canvas,[scalebarx, rr-3*artdesign.pixperlane/4],...
                                       '10 cm',...
                   'FontSize',ceil(artdesign.pixperlane/6), 'BoxOpacity',0.0);   
                canvas = insertText(canvas,[scalebarx+cs, scalebary],...
                                       '1m',...
                   'FontSize',ceil(artdesign.pixperlane/6), 'BoxOpacity',0.0);
            end
           %% finalize and save
            totalim = uint8(round(canvas - 1));  
            if showit
                 figure(2);   imshow(totalim); axis equal
            end
            switch initval.artdesign.quality
                case 'designrun',             
                    saveas(gcf, [cat_outname_path cat_outname_mat, '.jpg'], 'jpg'); 
                case 'photoprint'
                    imwrite(totalim, [cat_outname_path cat_outname_mat, '.jpg'], 'jpg'); 
            end
        end
    end   
    diary off;
    
    
    