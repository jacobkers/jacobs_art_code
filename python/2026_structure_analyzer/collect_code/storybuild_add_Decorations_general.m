function Chapters=storybuild_add_Decorations_general(Chapters,myArtspace,context,ch_i,sc_i,endofchapter)
%add fields providing a source to 'decoration' pictures. these are low-priority BW
%sketches to be used as simple fillers
%1point to directory using context code:
cnt_deco_pic=0; %
loc_source_context=Scroll_ImageDirs([myArtspace.Deco_pth,context, '\'],'*.jpg');
loc_source_general=Scroll_ImageDirs([myArtspace.Deco_pth,'A_Extra_vullers\'],'*.jpg');
%1) list context-specif pictures
[~,N_context]=size(loc_source_context); %can be empty!
for xd_i=1:N_context
    cnt_deco_pic=cnt_deco_pic+1;
    Chapters(ch_i).Sections(sc_i).decorations_general_names{cnt_deco_pic,1}=char(loc_source_context(xd_i).filname);
    Chapters(ch_i).Sections(sc_i).decorations_general_paths{cnt_deco_pic,1}=char(loc_source_context(xd_i).dirname);
    Chapters(ch_i).Sections(sc_i).decorations_general_types{cnt_deco_pic,1}='D';
    Chapters(ch_i).Sections(sc_i).decorations_general_hasbox{cnt_deco_pic,1}=0;
end
%2) list shuffleld general fillers (only if there a just a bit of
%decorations already)
if endofchapter
    [~,N_gen]=size(loc_source_general); %can be empty!
    [~,dice]=sort(rand(N_gen,1)); %random order index list
    for xd_i=1:N_gen
        xd_i_rand=dice(xd_i);
        cnt_deco_pic=cnt_deco_pic+1;  %note that we just continue counting
        Chapters(ch_i).Sections(sc_i).decorations_general_names{cnt_deco_pic,1}=char(loc_source_general(xd_i_rand).filname);
        Chapters(ch_i).Sections(sc_i).decorations_general_paths{cnt_deco_pic,1}=char(loc_source_general(xd_i_rand).dirname);
        Chapters(ch_i).Sections(sc_i).decorations_general_types{cnt_deco_pic,1}='D';
        Chapters(ch_i).Sections(sc_i).decorations_general_hasbox{cnt_deco_pic,1}=0;
    end
end
dum=1;