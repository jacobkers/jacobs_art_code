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
initval.addsold=1;
initval=Add_defaults(initval);

cur_code_pth=pwd;
cd ..
main_code_path=pwd;
addpath([main_code_path '\tools']);
cd(cur_code_pth);


initval.project_path=swap_path('Dropbox\JK_Art_recent\2021_ArtDataBaseWebsite\');
initval.ImageSourcePath=strcat(initval.project_path,'DataBase_Works\');

outpath=strcat(initval.project_path,'DataBase_Catalogs\');

initval.stripwidth=165; %10;  %25 %165 max
initval.number_rel_height=1/4;
catalogue='Zutphen';
%catalogue='ThisYear';
%catalogue='Bieb sGravezande';
%catalogue='LingePoli';
%catalogue='Katwijk';
catalogue='Beatrix';
catalogue='Kenia';
catalogue='All';

switch catalogue     
     case 'Kunsthal',       buildcatno=6;
     case 'AllSales',       buildcatno=4;
     case 'Animals',        buildcatno=7;
     case 'Antropomorphic', buildcatno=8;
     case 'Panoramas',      buildcatno=5;
          initval.striplength=ceil(25*initval.stripwidth);   %2000;  64 fits nice
     case 'Kunsthal',       buildcatno=6;
     case 'Science',        buildcatno=9;  
     case 'Public',         buildcatno=10;
         initval.striplength=ceil(40*initval.stripwidth);   %2000;  64 fits nice
     case 'All',            buildcatno=11; 
         initval.striplength=ceil(25*initval.stripwidth);   %2000;  64 fits nice
     case 'Weesp19',            buildcatno=12; 
         initval.striplength=ceil(13*initval.stripwidth);   %2000;  64 fits nice
     case 'Bieb sGravezande',            buildcatno=13; 
         initval.striplength=ceil(16*initval.stripwidth);   %2000;  64 fits nice   
     case 'ThisYear',            buildcatno=14; 
         initval.striplength=ceil(23*initval.stripwidth);   %2000;  64 fits nice 
     case 'Zutphen',            buildcatno=15; 
         initval.striplength=ceil(15*initval.stripwidth);   %2000;  64 fits nice
         
     case 'LingePoli',            buildcatno=16; 
         initval.striplength=ceil(14*initval.stripwidth);   %2000;  64 fits nice
     case 'Katwijk',            buildcatno=17; 
         initval.striplength=ceil(17*initval.stripwidth);   %2000;  64 fits nice
     case 'Beatrix',            buildcatno=18; 
         initval.striplength=ceil(17*initval.stripwidth);   %2000;  64 fits nice
     case 'Kenia',            buildcatno=19; 
         initval.striplength=ceil(17*initval.stripwidth);   %2000;  64 fits nice
end
[Headers,catnumbers,catstrings]=Cat100_GetSelectedCatalogue(buildcatno,initval);

dt = datestr(now, 'mmmm_dd_yyyy_HH_MM_SS');
nm=strcat(outpath,'Catalogue_',catalogue,'_made',dt,'W',num2str(initval.striplength));   
diary(strcat(nm,'.txt'));    

%% collect image sources, info
[catcount,~]=size(catnumbers);
 col_index=find(strcmp(Headers,'index')); %identify type column
 col_type=find(strcmp(Headers,'main/other')); %identify type column 
 col_place=find(strcmp(Headers,'place')); %identify type column
 col_technique=find(strcmp(Headers,'technique')); %identify type column
 col_filename=find(strcmp(Headers,'filename')); %identify type column
 col_ranked=find(strcmp(Headers,'ranking')); %identify type column
 col_sold=find(strcmp(Headers,'sold')); %identify type column
 col_owner=find(strcmp(Headers,'owner')); %identify type column
 col_show=find(strcmp(Headers,'show')); %identify type column
 col_where=find(strcmp(Headers,'where')); %identify type column
 col_lanes=find(strcmp(Headers,'lanes')); %identify type column
 col_price=find(strcmp(Headers,'price')); %identify type column
 col_aspectratio=find(strcmp(Headers,'aspectratio')); %identify type column
 col_year=find(strcmp(Headers,'year')); %identify type column
 
%Define some columns for selection
 FileIndex=catnumbers(1:end,col_index);
 Type=catstrings(1:end,col_type);
 Place=catstrings(1:end,col_place);
 Technique=catstrings(1:end,col_technique);
 FileNames=catstrings(1:end,col_filename);
 Ranking=catnumbers(1:end,col_ranked);
 Sold=catstrings(1:end,col_sold);
 Owner=catstrings(1:end,col_owner);
 Owner=catstrings(2:end,col_owner);
 Where=catstrings(2:end,col_where);
 Lanes=catnumbers(1:end,col_lanes);
 Price=catnumbers(1:end,col_price);
 AspectRatio=catnumbers(1:end,col_aspectratio);
 Year=catnumbers(1:end,col_year);

%% initializations; set blank strips; define the size of the strips; 
%a wider one for larger images
c0=1;   stripno=1;  all_im=[]; bands=1;
widelanefactor=3;
strip_im0=zeros(initval.stripwidth,initval.striplength,3)+initval.spacecolor;
if Lanes(1)>1 
    strip_im=repmat(strip_im0,widelanefactor,1);    stripunits=4*widelanefactor;
else
    strip_im=strip_im0;                             stripunits=4;
end  %wider for more lanes
ribb_im=zeros(initval.ribb,initval.striplength,3)+initval.ribbcolor;     %in between rows

%% Build pattern per page
pageno=1;
disp(['Page:' num2str(pageno,'%02.0f')]);
 for ii=1:catcount;
    	ImIdx=ii;  %placement order
        FileName=FileNames(ii); % name in dir  
        extrainfo.wasitsold=strcmp(Sold(ii),'y');
        catline=Cat100_Write_catalogue_line(Headers,catnumbers,catstrings,ImIdx,initval);
        disp(catline);    
        
        
        
        
        %% load art
            if (Lanes(ii)>1) stripunits=1/initval.number_rel_height*widelanefactor;
            else           stripunits=1/initval.number_rel_height;     end  %wider for more lanes
            artim=imread(strcat(initval.ImageSourcePath,char(FileName)));  
            outim= Build_CombiIm(strip_im,artim,stripunits,initval,ii,extrainfo);
             
            
            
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
                if Lanes(ii)>1, 
                    strip_im=repmat(strip_im0,widelanefactor,1); 
                    if Lanes(ii)>1,stripunits=2*widelanefactor;
                    else           stripunits=2;     end  %wider for more lanes
                else  strip_im=strip_im0; 
                    if Lanes(ii)>1,stripunits=2*widelanefactor;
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
                if (Lanes(ii)>1) stripunits=1/initval.number_rel_height*widelanefactor;
                else           stripunits=1/initval.number_rel_height;     end  %wider for more lanes
                outim= Build_CombiIm(strip_im,artim,stripunits,initval,ii,extrainfo);
                [~,c,~]=size(outim);
                strip_im=Pastit(strip_im,outim,c0);
                c0=c0+c;
            end
    if stripno>initval.stripsperpage; % new page!
            %save current im
            pageim = uint8(round(all_im - 1));   
            imwrite(pageim, [nm,'_page',num2str(pageno,'%02.0f'),'.jpg'], 'jpg'); 
            all_im=[];          %reset image
            pageno=pageno+1;    %increase page no
            stripno=1;%reset stripno
            disp(['Page:' num2str(pageno,'%02.0f')]);
    end           
            
 end
strip_im=Cat100_Justify_Strip( strip_im,initval);
all_im=[all_im; ribb_im; strip_im];         %last strip   


%% saving last page        
shwim = uint8(round(all_im - 1));
imshow(shwim);     
imwrite(shwim, [nm,'_page',num2str(pageno,'%02.0f'),'.jpg'], 'jpg');  
[r,c,~]=size(all_im);

%% some properties, handy for test runs
bandheightcm=118.9*initval.stripwidth/c;
diary off
clc;


function outim= Build_CombiIm(strip_im,artim,stripunits,initval,ii,extrainfo)
    %build combined number%artwork
    [rws,~]=size(strip_im);
    artim=Scale_it_cat(artim,10E6,rws);  %scale it 
    labelim=MakeNumberPicture(artim,ii,stripunits);            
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
          
  function initval=Add_defaults(initval);
        initval.addprice=0;
        initval.justify=0;
        initval.oneperline=0;
        initval.stripwidth=165; %10;  %25 %165 max
        initval.striplength=ceil(42*initval.stripwidth);   %2000;  64 fits nice
        initval.blanklabels=0;       
        initval.spacecolor=255;%230;%  230; %220;
        initval.ribbcolor=255;
        initval.ribbcolor=0;
        initval.stripsperpage=15;
        initval.ribb=ceil(initval.stripwidth/10);
        initval.ribb=ceil(initval.stripwidth/20); 
        
   
  

        

         


        
          
    
  