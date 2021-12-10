function A030_combine_results
%Test masking original with filament to keep lines edgy
close all;
maxsize=1000;
impth='C:\Users\jkerssemakers\Dropbox\JK_Art_recent\Continuous\matlab_art\2016_Filament Notes\Images\';
fil_impth=strcat(impth,'Filaments\');
datacontainer='C:\Users\jkerssemakers\Dropbox\JK_Art_recent\Continuous\matlab_art\2016_Filament Notes\';
files = dir(strcat(impth,'*.jpg')); 	
[ff,~]=size(files);   
for fil=1:ff
    %1Read an wall Photo; make it grey scale;     
    imname=files(fil).name;
    nme_template=files(fil).name(1:end-4);
    im=double(imread(strcat(impth,imname)));
    fil_files = dir([fil_impth,nme_template '*']);
    if isfield(fil_files(1), 'name')
        fil_imname=fil_files(1).name;
        fil_im=double(imread(strcat(fil_impth,fil_imname)));

        mask_im=1-((fil_im-min(fil_im(:)))/(max(fil_im(:))-min(fil_im(:))));
        %original re-scaling
        if maxsize>0, 
            im=double(Scale_it(im,maxsize,maxsize));
        end  
        [rr,cc,dd]=size(im); 
        imR=im(:,:,1);
        if dd>1
            imG=im(:,:,2);
            imB=im(:,:,3);
        else
            imG=imR;
            imB=imR;    
        end
        grey_im=-ceil(imB+imG+imR)/3;
        imout=double((grey_im));
        imout=255-(imout-min(imout(:))/range(imout(:)))*125;
        figure;
        subplot(2,2,1); pcolor(imout); shading flat; colormap bone;
        subplot(2,2,2); pcolor(fil_im); shading flat; colormap bone;
        %imshow(imout);
        %imout=uint8((imout)-1);
        %imwrite(imout,strcat(initval.filamentimagepth,outname));
        [~]=ginput(1);
    dum=1;
    end

end