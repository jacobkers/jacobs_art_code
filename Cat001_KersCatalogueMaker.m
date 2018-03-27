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

project_path='D:\jkerssemakers\_Recent\JK Art\2018_ArtDataBaseWebsite\';
ImageSourcePath=strcat(project_path,'DataBase_Works\');
outpath=strcat(project_path,'DataBase_Catalogs');

catalogue='Kunsthal'; 
switch catalogue     
    case 'Kunsthal'
        [Headers,catnumbers,catstrings]=Cat100_GetSelectedCatalogue(6);
        initval.justify=0;
        initval.oneperline=0;
        initval.stripwidth=165; %10;  %25 %165 max
        initval.striplength=ceil(42*initval.stripwidth);   %2000;  64 fits nice
        initval.blanklabels=0;       
        initval.spacecolor=255;%230;%  230; %220;
        initval.ribbcolor=255;
        ribb=ceil(initval.stripwidth/10); 
    case 'AllSales'
        [Headers,catnumbers,catstrings]=Cat100_GetSelectedCatalogue(4);
        initval.justify=0;
        initval.oneperline=0;
        initval.stripwidth=165; %10;  %25 %165 max
        initval.striplength=ceil(45*initval.stripwidth);   %2000;  64 fits nice
        initval.blanklabels=0;       
        initval.spacecolor=255;%230;%  230; %220;
        initval.ribbcolor=255;
        ribb=ceil(initval.stripwidth/10);   
     case 'Panoramas'
        [Headers,catnumbers,catstrings]=Cat100_GetSelectedCatalogue(5);
        initval.justify=0;
        initval.oneperline=0;
        initval.stripwidth=165; %10;  %25 %165 max
        initval.striplength=ceil(60*initval.stripwidth);   %2000;  64 fits nice
        initval.blanklabels=0;       
        initval.spacecolor=255;%230;%  230; %220;
        initval.ribbcolor=255;
        ribb=ceil(initval.stripwidth/10);   
     case 'Kunsthal'
        [Headers,catnumbers,catstrings]=Cat100_GetSelectedCatalogue(6);
        initval.justify=0;
        initval.oneperline=0;
        initval.stripwidth=165; %10;  %25 %165 max
        initval.striplength=ceil(60*initval.stripwidth);   %2000;  64 fits nice
        initval.blanklabels=0;       
        initval.spacecolor=255;%230;%  230; %220;
        initval.ribbcolor=255;
        ribb=ceil(initval.stripwidth/10);   
end

dt = datestr(now, 'mmmm_dd_yyyy_HH_MM_SS');
nm=strcat(outpath,'Catalogue_',catalogue,'_made',dt,'W',num2str(initval.striplength),'.jpg');   
diary(strcat(nm(1:end-4),'.txt'));    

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
 
%Define some columns for selection
 FileIndex=catnumbers(1:end,col_index);
 Type=catstrings(1:end,col_type);
 Place=catstrings(1:end,col_place);
 Technique=catstrings(1:end,col_technique);
 FileNames=catstrings(1:end,col_filename);
 Ranking=catnumbers(1:end,col_ranked);
 Sold=catstrings(1:end,col_sold);
 Owner=catstrings(1:end,col_owner);


%% initializations; set blank strips; define the size of the strips; 
%a wider one for larger images
c0=1;   stripno=1;  all_im=[]; bands=1;
strip_im=zeros(initval.stripwidth,initval.striplength,3)+initval.spacecolor;
ribb_im=zeros(ribb,initval.striplength,3)+initval.ribbcolor;     %in between rows

%% Build pattern
 for ii=1:catcount;
    	ImIdx=ii;  %placement order
        FileName=FileNames(ii); % name in dir         
        catline=Cat100_Write_catalogue_line(Headers,catnumbers,catstrings,ImIdx);
        disp(catline);    
            %% load and combine art and label
            artim=imread(strcat(ImageSourcePath,char(FileName)));  
            [rws,~]=size(strip_im);
            artim=Scale_it(artim,10E6,rws);  %scale it 
            
            %labelim=imread(strcat(LabelList(ii).dirname,'\',LabelList(ii).filname));                        %load label
            labelim=MakeNumberPicture(artim,ii);            
            labelim=Scale_it(labelim,10E6,rws);  %scale it
 
            if initval.blanklabels, %erase label number
                labelim=initval.spacecolor+0*labelim;
            end           
                      
            [rL,cL,~]=size(labelim);
            [~,cA, rgb2]=size(artim);
            outim=zeros(rL,cL+cA,rgb2);
            for j=1:3
                if rgb2==3, 
                    outim(:,:,j)=[labelim  squeeze(artim(:,:,j))];end
                if rgb2==1, 
                    outim(:,:,j)=[labelim  squeeze(artim(:,:))];end
            end
            
            
       %% paste label&image into a strip 
            [~,c,~]=size(outim);
            if c0+c <initval.striplength&initval.oneperline ==0       %just paste it      
               strip_im=Pastit(strip_im,outim,c0);
                c0=c0+c;
            else                    %strip full; new band 
                bands=bands+1; 
                strip_im=Cat100_Justify_Strip( strip_im,initval);
                all_im=[all_im; ribb_im; strip_im;];
                c0=1;
                strip_im=zeros(initval.stripwidth,initval.striplength,3)+initval.spacecolor; 
                stripno=stripno+1;
                strip_im=Pastit(strip_im,outim,c0);
                c0=c0+c;
            end   
 end 
strip_im=Cat100_Justify_Strip( strip_im,initval);
all_im=[all_im; ribb_im; strip_im];         %last strip   
 
%% saving         
shwim = uint8(round(all_im - 1));
imshow(shwim);     
imwrite(shwim, nm, 'jpg');  
[r,c,~]=size(all_im);
total_length_inbandunits=r*c/(initval.stripwidth)^2 

%% some properties, handy for test runs
bands;
ratio=c/r;
bandheightcm=118.9*initval.stripwidth/c;
diary off
clc;
    

   
  

        

         


        
          
    
  