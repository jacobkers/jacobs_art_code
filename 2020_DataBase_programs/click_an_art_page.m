function click_an_art_page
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
curpth=pwd;
mainpath=swap_path('\Dropbox\JK_Art_recent\Continuous\matlab_art_output\2021_Verhalen\Output\');
bookpath=[mainpath 'Book_Klad\Catalogue_Book_Klad_madeJanuary_11_2022_23_20\'];
cd(bookpath);
pagefiles=dir('*.jpg');
cd(curpth);
LP=length(pagefiles);
exist_clicked_data=(exist([bookpath 'clickresults.mat'])==2);
if exist_clicked_data
   load([bookpath 'clickresults.mat'], 'clicked_names','last_page');
else
    clicked_names=[{}]; 
    last_page=0;
end

cnt=0;
for pgi=last_page+1:LP
    pagename=pagefiles(pgi).name;
    pageim=imread([bookpath pagename]);
    pagemat=load([bookpath 'cat_mats\' pagename(1:end-4) '.mat']);
    imshow(pageim);
    but=1;
    while but==1;
        [cpix,rpix,but]=ginput(1);
        
            
            r0=(rpix/pagemat.pixperlane);
            c0=(cpix/pagemat.pixperlane);
            ri=pagemat.placelist(:,1);
            ci=pagemat.placelist(:,2);
            radii=((ri-r0).^2+(ci-c0).^2).^0.5;
            [dist,idx]=min(radii);
            imidx=pagemat.placelist(idx,3);
            if ~(but==3) %if NOT right-click
                cnt=cnt+1;
                clicked_names(cnt,:)=(pagemat.IM_props.names(imidx));
                title(Replace_underscores(char(clicked_names(cnt))));
                last_page=pgi;
                if pgi==1
                    save([bookpath 'clickresults.mat'], 'clicked_names', 'last_page');            
                else
                    save([bookpath 'clickresults.mat'], 'clicked_names', 'last_page','-append');
                end         
            end
    end
end
dum=1;