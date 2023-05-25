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
repeat_last_page=1;
curpth=pwd;
mainpath=swap_path('\Dropbox\JK_Art_recent\Continuous\matlab_art_output\2021_Verhalen\Output\');
switch 8
    case 1, clickpath=[mainpath 'Book_Klad\Catalogue_Book_Klad_all_aboverank_3\'];
    case 2, clickpath=[mainpath 'Book_Klad\Catalogue_Book_Klad_nostory_and_cursus\'];
    case 3, clickpath=[mainpath 'Book_Klad\Catalogue_Book_Klad_ding_dier_curi_sci\'];
    case 4, clickpath=[mainpath 'Book_Klad\Catalogue_Book_Klad_madeJanuary_goodones_left\'];
    case 5, clickpath=[mainpath 'Book_All\Catalogue_Book_All_madeJanuary_24_2022_20_26\'];
    case 6, clickpath=[mainpath 'Book_All\Catalogue_Book_All_madeAugust_05_2022_13_26\'];
    case 7, clickpath=[mainpath 'Book_All\Catalogue_Book_All_madeJanuary_23_2023_21_39\'];
    case 8, clickpath=[mainpath 'Book_All\Catalogue_Book_All_madeMay_25_2023_07_50\'];
end
 
cd(clickpath);
pagefiles=dir('*.jpg');
cd(curpth);
LP=length(pagefiles);
exist_clicked_data=(exist([clickpath 'clickresults.mat'])==2);
if exist_clicked_data
   load([clickpath 'clickresults.mat'], 'clicked_names','last_page');
   if repeat_last_page,
       last_page=last_page-1
   end 
else
    clicked_names=[{}]; 
    last_page=0;
end
figure('Units','normalized','Position',[0 0 1 1]);
cnt=0;
up_or_down_list=[0];
for pgi=last_page+1:LP
    pagename=pagefiles(pgi).name;
    pageim=imread([clickpath pagename]);
    pagemat=load([clickpath 'cat_mats\' pagename(1:end-4) '.mat']);
    figure(1);
    imshow(pageim);
    set(gcf, 'units', 'normalized', 'position', [0 0 1 1]);
    [rmax,cmax,~]=size(pageim);
    stay_on_page=1;
    clicked_names(1)={'No Name'};
    while stay_on_page==1
        [cpix,rpix,up_or_down]=ginput(1);
            r0=(rpix/pagemat.artdesign.pixperlane);
            c0=(cpix/pagemat.artdesign.pixperlane);
            ri=pagemat.placelist(:,1);
            ci=pagemat.placelist(:,2);
            radii=((ri-r0).^2+(ci-c0).^2).^0.5;
            [dist,idx]=min(radii);
            imidx=pagemat.placelist(idx,3);
            stay_on_page=(cpix<cmax);
            if stay_on_page 
                cnt=cnt+1;
                clicked_names(cnt,:)=(pagemat.IM_props.names(imidx));
                up_or_down_list(cnt,:)=1*(up_or_down==1)+-1*(up_or_down==3);  %replace by but
                title(Replace_underscores(char(clicked_names(cnt))));      
            end
            last_page=pgi;
            save([clickpath 'clickresults.mat'], 'clicked_names', 'up_or_down_list','last_page');    
    end
end
dum=1;