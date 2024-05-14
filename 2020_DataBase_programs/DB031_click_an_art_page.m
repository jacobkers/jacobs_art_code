function DB031_click_an_art_page
 %placelist shows r,c coordinates in lane units of the CENTER coordinate of
    %the image
    %From FindFreepositions:
    %     size of eachimage is determined by # of lanes OR size
    %     Lanes_to_cover=DB_props.Lanes_to_cover;   
    %     striplengths=Lanes_to_cover.*Im_field.aspectratios; 
    %     this_striplength=min([floor(canvas_w) striplengths(this_ix)]);
    %     this_Lanes_to_cover=Lanes_to_cover(this_ix);
    %     xhdist=(this_striplength)/2; 
    %     yhdist=(this_Lanes_to_cover)/2;
quarterzoom=1;  %1: whole image; 4: use overlapping quarters per page
repeat_last_page=1; %if 0, goes to next page after last page
curpth=pwd;
mainpath=swap_path('\Dropbox\JK_Art_recent\Continuous\matlab_art_output\2021_Verhalen\Output\');
switch 9
    case 1, clickpath=[mainpath 'Book_Klad\Catalogue_Book_Klad_all_aboverank_3\'];
    case 2, clickpath=[mainpath 'Book_Klad\Catalogue_Book_Klad_nostory_and_cursus\'];
    case 3, clickpath=[mainpath 'Book_Klad\Catalogue_Book_Klad_ding_dier_curi_sci\'];
    case 4, clickpath=[mainpath 'Book_Klad\Catalogue_Book_Klad_madeJanuary_goodones_left\'];
    case 8, clickpath=[mainpath 'Book_All\Catalogue_Book_All_madeJune_06_2023_18_30\'];
    case 9, clickpath=[mainpath 'Book_All\Catalogue_Book_All_madeJanuary_01_2024_17_15\'];
end

cd(clickpath);
pagefiles=dir('*.jpg');
cd(curpth);
LP=length(pagefiles);
switch 1
    case 1
        exist_clicked_data=(exist([clickpath 'clickresults.mat'])==2);
        if exist_clicked_data
           load([clickpath 'clickresults.mat'], 'clicked_names', 'up_or_down_list','last_page');
           if repeat_last_page,
               last_page=last_page-1
           end 
        else
            %null it
            clicked_names=[{}]; 
            up_or_down_list=[0];
            last_page=0;
        end
    case 2
        %null it, choose start
            clicked_names=[{}]; 
            up_or_down_list=[0];
            last_page=93; %0        
end


figure('Units','normalized','Position',[0 0 1 1]);
cnt=0;
for pgi=last_page+1:LP    
        pagename=pagefiles(pgi).name;
        pageim=imread([clickpath pagename]);
        pagemat=load([clickpath 'cat_mats\' pagename(1:end-4) '.mat']);
        for qt=1:quarterzoom
            [q_pageim,QXX,QYY]=build_quarter_im(pageim,quarterzoom, qt);
%              
%                  show
%                  click
%                  translate coordinates back
            figure(1);
            imshow(q_pageim);
            set(gcf, 'units', 'normalized', 'position', [0 0 1 1]);
            [rq_max,cq_max,~]=size(q_pageim);
            stay_on_q_page=1;
            clicked_names(1)={'No Name'};
            while stay_on_q_page==1
                    [cpix_q,rpix_q,up_or_down]=ginput(1);
                    stay_on_q_page=(cpix_q<cq_max);  %AND stay on sub_page
                    if stay_on_q_page 
                        cnt=cnt+1;
                        [cpix,rpix]=restore_full_coordinates(cpix_q,rpix_q,QXX,QYY);
                        r0=(rpix/pagemat.artdesign.pixperlane);
                        c0=(cpix/pagemat.artdesign.pixperlane);
                        ri=pagemat.placelist(:,1);
                        ci=pagemat.placelist(:,2);
                        radii=((ri-r0).^2+(ci-c0).^2).^0.5;
                        [dist,idx]=min(radii);
                        imidx=pagemat.placelist(idx,3);
                        clicked_names(cnt,:)=(pagemat.IM_props.names(imidx));
                        up_or_down_list(cnt,:)=1*(up_or_down==1)+-1*(up_or_down==3);  %replace by but
                        title(Replace_underscores(char(clicked_names(cnt))));      
                    end
            end
        end  %quarterzoom
        last_page=pgi;
        save([clickpath 'clickresults.mat'], 'clicked_names', 'up_or_down_list','last_page');    
end

function [q_pageim,QXX,QYY]=build_quarter_im(pageim,quarterzoom, qt)
     [rr,cc,~]=size(pageim);
    [XX,YY]=meshgrid(1:cc,1:rr);
if quarterzoom>1
    overlap=0.1;
    [rr,cc,~]=size(pageim);
    [XX,YY]=meshgrid(1:cc,1:rr);
    switch qt
        case 1 %TL
            lox=1;  hix=ceil((1+overlap)*cc/2);
            loy=1;  hiy=ceil((1+overlap)*rr/2);
       case 2  %TR
            lox=ceil((1-overlap)*cc/2)+1; hix=cc;
            loy=1;  hiy=ceil((1+overlap)*rr/2); 
       case 3  %BR
            lox=ceil((1-overlap)*cc/2)+1; hix=cc;
            loy=ceil((1-overlap)*rr/2)+1; hiy=rr;
       case 4  %BR
            lox=1;  hix=ceil((1+overlap)*cc/2);
            loy=ceil((1-overlap)*rr/2)+1; hiy=rr;
    end
    q_pageim=pageim(loy:hiy,lox:hix,:);
    QXX=XX(loy:hiy,lox:hix);
    QYY=YY(loy:hiy,lox:hix);
else
    q_pageim=pageim;
    QXX=XX;
    QYY=YY;
end

 function [cpix,rpix]=restore_full_coordinates(cpix_q,rpix_q,QXX,QYY);
 %translate these points to full-page coordinates 
 
 cpix_q=round(cpix_q);
 rpix_q=round(rpix_q);
 cpix=QXX(rpix_q,cpix_q);
 rpix=QYY(rpix_q,cpix_q);
        
