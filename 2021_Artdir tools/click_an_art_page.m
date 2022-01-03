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
for pgi=1:58
path1='C:\Users\jkerssemakers\Dropbox\JK_Art_recent\Continuous\matlab_art_output\2021_Verhalen\Output\DB040_Book_All\Catalogue_DB040_Book_All_madeJanuary_02_2022_22_57\';
pagename=['Cat_DB040_Book_All_page', num2str(pgi,'%03.0f')];
pageim=imread([path1 pagename '.jpg']);
pagemat=load([path1 'cat_mats\' pagename '.mat']);
imshow(pageim);
but=1;
filname=[{}]; cnt=0;
while but==1;
    cnt=cnt+1
    [cpix,rpix,but]=ginput(1);
    r0=(rpix/pagemat.pixperlane);
    c0=(cpix/pagemat.pixperlane);
    ri=pagemat.placelist(:,1);
    ci=pagemat.placelist(:,2);
    radii=((ri-r0).^2+(ci-c0).^2).^0.5;
    [dist,idx]=min(radii);
    imidx=pagemat.placelist(idx,3);
    filname(cnt,:)=(pagemat.IM_props.names(imidx));
    title(Replace_underscores(char(filname(cnt))));
    filname
    save([pagename '_clickresults.mat'], 'filname');
end
end
dum=1;