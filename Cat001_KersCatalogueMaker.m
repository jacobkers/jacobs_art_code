function KersCatalogueMaker
%This function creates a catalogue. Images are loaded according to an
% excel catalogue that specifies:
% 1) placing order
% 2)'big' or 'small' works (big works get more space
% in addition, the excel list is transformed in a command line output that 
% can be pasted into a word file
%images are pulled from an 'image archive'
%Jacob Kers, 2016---------------------------------
close all;
imagedatabase_list='D:\jkerssemakers\My Documents\JK Art Archive\Art_Images 2016 and before\';
projects_path='D:\jkerssemakers\My Documents\JK Art Recent\';

expo='Revaleiland2016'; 
switch expo     
    case 'Revaleiland2016'
        excelname='Catalogus Revaleiland.xlsx';
        initval.justify=0;
        initval.oneperline=0;
        thinworks=1;
        if thinworks
            initval.stripwidth=165; %10;  %25 %165 max
            initval.striplength=ceil(40*initval.stripwidth);   %2000;  64 fits nice
            initval.blanklabels=0;
        else
            initval.stripwidth=4*165; %10;  %25 %165 max
            initval.striplength=ceil(30*initval.stripwidth/2.3);   %2000;  64 fits nice
            initval.blanklabels=0;
        end
        
        initval.spacecolor=255;%230;%  230; %220;
        initval.ribbcolor=255;
        ribb=ceil(initval.stripwidth/10);        
end

%% collect image sources, info
LabelList=Scroll_ImageDirs(pwd,'Numberlist*.jpg');
ExpoSource=Scroll_ImageDirs(projects_path,excelname);
[catnums,cattext]= xlsread(strcat(ExpoSource(1).dirname,'\',ExpoSource(1).filname));


%% initializations; set blank strips; define the size of the strips; 
%a wider one for larger images
c0=1;   stripno=1;  all_im=[]; bands=1;
strip_im=zeros(initval.stripwidth,initval.striplength,3)+initval.spacecolor;
ribb_im=zeros(ribb,initval.striplength,3)+initval.ribbcolor;     %in between rows

%% Build pattern
 for ii=1:catcount;
    	ImIdx=find(catnums(:,1)==ii);  %placement order
        FileName=strcat(char(cattext(ImIdx+1,2)),'.jpg'); % name in dir
        ImageSource=Scroll_ImageDirs(imagedatabase_list,FileName);
        if isempty(ImageSource(1).filname), 
            disp(strcat('image not found:',FileName));
        else            
            Write_catalogue_line(FileName,catnums,ImIdx);
            
            %% load and combine art and label
            artim=imread(strcat(ImageSource(1).dirname,'\',ImageSource(1).filname));
            [ww,~]=size(strip_im);
            artim=Scale_it(artim,ww,'width');  %scale it 
            
            labelim=imread(strcat(LabelList(ii).dirname,'\',LabelList(ii).filname));                        %load label
            labelim=Scale_it(labelim,ww,'width');  %scale it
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
            if c0+c <=initval.striplength&initval.oneperline ==0       %just paste it      
               strip_im=Pastit(strip_im,outim,c0);
                c0=c0+c;
            else                    %new band 
                bands=bands+1;          
                strip_im=Justify_Strip( strip_im,initval);
                all_im=[all_im; ribb_im; strip_im;];
                c0=1;
                strip_im=zeros(initval.stripwidth,initval.striplength,3)+initval.spacecolor; 
                stripno=stripno+1;
                strip_im=Pastit(strip_im,outim,c0);
                c0=c0+c;
            end   
        end
 end
  shwim = uint8(round(all_im - 1));
  imshow(shwim);
 
 %% saving
    strip_im=Justify_Strip( strip_im,initval);
    all_im=[all_im; ribb_im; strip_im];         %last strip 
    shwim = uint8(round(all_im - 1));
    imshow(shwim);     
    dt = datestr(now, 'mmmm_dd_yyyy_HH_MM_SS');
    nm=strcat(pwd,'\',dt,'W',num2str(initval.striplength),'.jpg');
    imwrite(shwim, nm, 'jpg');  
    [r,c,~]=size(all_im);
    total_length_inbandunits=r*c/(initval.stripwidth)^2 

    %% some properties, handy for test runs
    bands
    ratio=c/r
    bandheightcm=118.9*initval.stripwidth/c
    

    function Write_catalogue_line(FileName,catnums,ImIdx);
        %build catalogue text line
        placeno=num2str((catnums(ImIdx,1)));
        width=num2str((catnums(ImIdx,4)));
        height=num2str(catnums(ImIdx,5));
        tech=char(cattext(ImIdx+1,3));
        price=num2str((catnums(ImIdx,6))); 
        disp([placeno, blanks(1) ,'"',FileName(12:end-4),'"',blanks(1), ...
             tech, ';',blanks(1), width, 'x',height,'cm', blanks(1),...
             '(',FileName(1:4),')',blanks(1), 'Eur' ,blanks(1), price,',-' ]) ;  
  

        

         


        
          
    
  