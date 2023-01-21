function Chapters=storybuild_add_Decorations_general(Chapters,myArtspace,context,ch_i,sc_i)
%add fields providing a source to 'decoration' pictures. these are low-priority BW
%sketches to be used as simple fillers
%1point to directory using context code:
cnt_deco_pic=0; %
loc_source=Scroll_ImageDirs([myArtspace.Deco_pth,context, '\'],'*.jpg');
[~,Wloc]=size(loc_source); %can be empty!
for xd_i=1:Wloc
    cnt_deco_pic=cnt_deco_pic+1;
    Chapters(ch_i).Sections(sc_i).decorations_general_names{cnt_deco_pic,1}=char(loc_source(xd_i).filname);
    Chapters(ch_i).Sections(sc_i).decorations_general_paths{cnt_deco_pic,1}=char(loc_source(xd_i).dirname);
    Chapters(ch_i).Sections(sc_i).decorations_general_types{cnt_deco_pic,1}='D';
    Chapters(ch_i).Sections(sc_i).decorations_general_hasbox{cnt_deco_pic,1}=0;
end
dum=1;