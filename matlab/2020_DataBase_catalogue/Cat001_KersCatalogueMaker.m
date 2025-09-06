function Cat001_KersCatalogueMaker
%This function creates a catalogue. Images are loaded according to an
% excel catalogue that specifies:
% 1) placing order
% 2)'big' or 'small' works (big works get more space
% in addition, the excel list is transformed in a command line output that 
% can be pasted into a word file
%images are pulled from an 'image archive'
%Jacob Kers, 2016---------------------------------

close all; clc; clear all

catalogue='Bolwerck';

initval=Cat000_CatalogueConfigs(catalogue);
[Headers,catnumbers_sel,catstrings_sel,ori_row_indices,entries]=Cat100_GetSelectedCatalogue(initval);

dt = datestr(now, 'mmmm_dd_yyyy_HH_MM');
cat_outname=strcat('Catalogue_',catalogue,'_made',dt);
cat_dir=[initval.outpath cat_outname '\'];
if ~exist(cat_dir), mkdir(cat_dir);end
diary(strcat(cat_dir,cat_outname,'.txt'));    

[catcount,~]=size(catnumbers_sel);

%% initializations; set blank strips; define the size of the strips; 
%a wider one for larger images
c0=1;   stripno=1;  all_im=[]; bands=1;
widelanefactor=3;
strip_im0=zeros(initval.stripwidth,initval.striplength,3)+initval.spacecolor;
if entries.Lanes(1)>1 
    strip_im=repmat(strip_im0,widelanefactor,1);    stripunits=4*widelanefactor;
else
    strip_im=strip_im0;                             stripunits=4;
end  %wider for more lanes
ribb_im=zeros(initval.ribb,initval.striplength,3)+initval.ribbcolor;     %in between rows

%% Build pattern per page until end of list
pageno=1;
page_list=[];
disp(['Page:' num2str(pageno,'%02.0f')]);
 for ii=1:catcount;
    	ImIdx=ii;  %placement order
        if strfind(catalogue, 'All_Screen'),
            list_no=entries.FileIndex(ImIdx);  %original excel index
        else
            list_no=ImIdx;  %regular increase
        end
        FileName=entries.FileNames(ii); % name in dir 
        page_list=[page_list; [pageno ori_row_indices(ii)]];
        extrainfo.wasitsold=strcmp(entries.Sold(ii),'y');
        catline=Cat100_Write_catalogue_line(Headers,entries,list_no,ii,initval);
        disp(catline);    
        
        %% load art
            if (entries.Lanes(ii)>1) stripunits=1/initval.number_rel_height*widelanefactor;
            else           stripunits=1/initval.number_rel_height;     end  %wider for more lanes
            artim=imread(strcat(initval.ImageSourcePath,char(FileName)));  
            outim= Build_CombiIm(strip_im,artim,stripunits,initval,list_no,extrainfo);
                       
       %% paste label&image into a strip 
            [~,c,~]=size(outim);
            if (c0+c <initval.striplength) & (initval.oneperline ==0) 
                %just paste it      
               strip_im=Pastit(strip_im,outim,c0);
                c0=c0+c;
            else                    %strip full; new line
                bands=bands+1; 
                strip_im=Cat100_Justify_Strip( strip_im,initval);
                
                %make sure picture to add is not exceeding strip length
                [rra,cca,dda]=size(all_im);
                [rrs,ccs,dds]=size(strip_im);
                if ccs~=initval.striplength
                    strip_im=Scale_it_cat(strip_im,initval.striplength,1E6);
                end                 
                if cca>0
                       all_im=[all_im; ribb_im; strip_im;];
                else
                       all_im=[ribb_im; strip_im;];
                end
                c0=1;
                strip_im=strip_im0; 
                if entries.Lanes(ii)>1, 
                    strip_im=repmat(strip_im0,widelanefactor,1); 
                    if entries.Lanes(ii)>1,stripunits=2*widelanefactor;
                    else           stripunits=2;     end  %wider for more lanes
                else  strip_im=strip_im0; 
                    if entries.Lanes(ii)>1,stripunits=2*widelanefactor;
                    else           stripunits=2;     end  %wider for more lanes
                end
                   stripno=stripno+1;
                if ii==20; 
                    dum=1; end
                [ro,~,~]=size(outim); [rs,~,~,]=size(strip_im);
                if ro~=rs 
                    outim=Scale_it_cat(outim,10E6,rs);  %rescale it   
                end
                %rebuild outim
                if (entries.Lanes(ii)>1) stripunits=1/initval.number_rel_height*widelanefactor;
                else           stripunits=1/initval.number_rel_height;     end  %wider for more lanes
                outim= Build_CombiIm(strip_im,artim,stripunits,initval,list_no,extrainfo);
                [~,c,~]=size(outim);
                strip_im=Pastit(strip_im,outim,c0);
                c0=c0+c;
            end
    if stripno>initval.stripsperpage; % new page!
            %save current im
            pageim = uint8(round(all_im - 1));   
            imwrite(pageim, [cat_dir cat_outname,'_page',num2str(pageno,'%02.0f'),'.jpg'], 'jpg'); 
            save([cat_dir cat_outname '_pagelist.mat'], 'page_list');
            all_im=[];          %reset image
            pageno=pageno+1;    %increase page no
            stripno=1;%reset stripno
            disp(['Page:' num2str(pageno,'%02.0f')]);
    end           
            
 end
strip_im=Cat100_Justify_Strip( strip_im,initval);
all_im=[all_im; ribb_im; strip_im];         %last strip   


%% saving last page and pagelist       
shwim = uint8(round(all_im - 1));
imshow(shwim);     
imwrite(shwim, [cat_dir cat_outname,'_page',num2str(pageno,'%02.0f'),'.jpg'], 'jpg');
save([cat_dir cat_outname '_pagelist.mat'], 'page_list');
[r,c,~]=size(all_im);

%% some properties, handy for test runs
bandheightcm=118.9*initval.stripwidth/c;
diary off
clc;


function outim= Build_CombiIm(strip_im,artim,stripunits,initval,ii,extrainfo)
    %build combined number%artwork
    [rws,~]=size(strip_im);
    artim=Scale_it_cat(artim,10E6,rws);  %scale it 
    [hh_in,cc_in,dd_in]=size(artim);
    labelim=MakeNumberPicture(hh_in,cc_in,ii,stripunits,'horizontal','loadnumbers',initval);            
    labelim=Scale_it_cat(labelim,10E6,rws);  %scale it
    if initval.blanklabels, %erase label number
        labelim=initval.spacecolor+0*labelim;
    end            
    [rL,cL,~]=size(labelim);
    [~,cA, rgb2]=size(artim);
    outim=zeros(rL,cL+cA,rgb2);
    for j=1:3
        if rgb2==3 
            outim(:,:,j)=[labelim  squeeze(artim(:,:,j))];
            if extrainfo.wasitsold
                [rL,cL,~]=size(labelim);
                outim(1:ceil(rL/10),ceil(cL*(1-1/10)):cL,2:3)=0;
            end
        end
        if rgb2==1 
            outim(:,:,j)=[labelim  squeeze(artim(:,:))];
            if extrainfo.wasitsold
                [rL,cL,~]=size(labelim);
                outim(1:ceil(rL/10),1:ceil(cL/10))=0;
            end
        end
    end
     
  