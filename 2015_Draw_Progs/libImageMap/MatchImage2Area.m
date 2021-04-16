function matchlist=MatchImage2Area(initval) 
%-----------------------------------------------------
%This function maps properties of a list of images to properties of a list
%of areas. Properties to be matched are aspect ratio, brightness, color (RGB).
%input1: image properties: as rows[filcode_a filcode_b w h  Av_red Av_gre Av_blu]
%input2:area properties: rows[pos_w0 pos_h0 w h  Av_red Av_gre Av_blu]'
%output:area-image matches rows[filcode_a filcode_b w0 h0 w h cR cG cB]
%....with c a change factor to adapt the image slightly

%note: areas from color image, for a start

%Jacob Kerssemakers, 23-1-2007
%-------------------------------------------------------------

%settings
k1=1;   %relative weight of aspect ratio to brightness
k2=5;   %relative weight of color to brightness

% get lists
initval.inpath='D:\Jacob\Art\0_Website\Science_Illustration\Done';
%initval.inpath='D:\Jacob\Art\FlowersJacob\Resized';
cd(initval.inpath);
PathName=initval.inpath;
areas=load('Areas.csv');                %rows[pos_w0 pos_h0 w h  Av_red Av_gre Av_blu]'
images=load('ImageProps.csv');          %rows[filcode_a filcode_b w h  Av_red Av_gre Av_blu]

la=length(areas);
li=length(images);
di_ai=zeros(li);                        %array to fill with distances
matchlist=[];;                          %[filcode_a filcode_b w0 h0 w h cR cG cB]

for i=1:la
    msg=strcat('file ', int2str(i), ' from ',int2str(la));, disp(msg);
    GrA=mean(areas(i,5:7));             %brightness
    AsA=areas(i,4)/areas(i,3);          %aspect ratio, h/w
    ReA=areas(i,5);                     %Red
    GreA=areas(i,6);                    %Green
    BluA=areas(i,7);                    %Blue
     for j=1:li
        Gri=mean(images(j,5:7));        %brightness
        Asi=images(j,4)/images(j,3);    %aspect ratio, h/w
        Rei=images(j,5);                %Red
        Grei=images(j,6);               %Green
        Blui=images(j,7);               %Blue
        %squared weighted distance image to area: 
        if (Grei==0 & Blui==0) %b/w image
            d_ai(j)=0*(01-Gri/GrA)^2 + k1*(1-Asi/AsA)^2 +k2*((1-Rei/ReA)^2 +(1-Grei/GreA)^2 + (1-Blui/BluA)^2);
        else
            d_ai(j)=0*(01-Gri/GrA)^2 + k1*(1-Asi/AsA)^2 +k2*((1-Rei/ReA)^2 +(1-Grei/GreA)^2 + (1-Blui/BluA)^2);
        end
    end
    [bestmatch,idx]=min(d_ai);          %Best (non-unique) image
    ch_w=areas(i,3)/images(idx,3);      %ratio of widths
    ch_w=areas(i,4)/images(idx,4);      %ratio of heights
    ch_Red=images(idx,5)/areas(i,5);    %ratio of Red
    ch_Gre=images(idx,6)/areas(i,6);    %ratio of Green
    ch_Blu=images(idx,7)/areas(i,7);    %Ratio of Blue
    
    
    matchlist=[matchlist [images(idx,1) images(idx,2) areas(i,1) areas(i,2) areas(i,3) areas(i,4) ch_Red ch_Gre ch_Blu]']; 
                        %[filcode_a filcode_b w0 h0 w h cR cG cB]
end
matchlist=matchlist'
dlmwrite('Matchlist.txt',matchlist,'\t');
csvwrite('Matchlist.csv',matchlist);
