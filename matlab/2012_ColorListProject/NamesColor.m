function [description,near_rgb]=NamesColor(rgb);
    %this function finds the best match for a RGB set for a fitting name;

    initval.inpath='D:\jkerssemakers\My Documents\Art_and_Leisure\Art\MatlabImageMap\ColorListProject\';
    initval.colornames='color_A_namesonly.txt';
    initval.colorcodes='color_B_RGBonly.txt';

%     while 1==1
%     rgb=ceil(rand(1,3)*255);
    
    source1=strcat(initval.inpath,initval.colornames); %the 'names' list
    source2=strcat(initval.inpath,initval.colorcodes); %the 'rgb' list

    RGB_names=textread(source1, '%s\r');
    RGB_codes=dlmread(source2);
     
    tonename=Get_Tone(rgb);
    [colorname,near_rgb]=Get_colorname(rgb,RGB_names,RGB_codes);
    description=strcat(tonename, '-', colorname);

%     im(:,:,1)=rgb(1);
%     im(:,:,2)=rgb(2);
%     im(:,:,3)=rgb(3);
%     temp_im=uint8(round(im-1));
%     imagesc(temp_im); hold
%     title(description);
%     [~]=ginput(1);
%     end
end


function tonename=Get_Tone(rgb)
%this function returns a description for tone

    tone=ceil(mean(rgb)/50);
dum=1;
    switch tone
        case 1, tonename='heel donker';
        case 2, tonename='donker';
        case 3, tonename='mid';
        case 4, tonename='licht';
        case 5, tonename='hel';
        case 6, tonename='wit';
    end
end
 
function [colorname,near_rgb]=Get_colorname(rgb,RGB_names,RGB_codes);
%Find best-matching code&name from a list (based on minimal RGB 'distance'
    lr=length(RGB_codes);
    [mindist,idx]=min(sqrt(sum(((RGB_codes-repmat(rgb,lr,1)).^2)'))'); %nearest rgb
    colorname=RGB_names(idx,:);
    near_rgb=RGB_codes(idx,:);
end

