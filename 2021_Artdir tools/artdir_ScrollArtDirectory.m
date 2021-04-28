function dum=artdir_ScrollArtDirectory
%This stub loads *.jpg from my art directories and stores them in one
%common directory. If they have 'DSC', 'IMAG' or a number (?) in their
%name, they are presented for judgment. If art, they are stored with a
%proper name added.

%First, build a directory scroller
initval.savethem=0;
do_singledir=0;
countit=0;
initval.singledir=...  
'D:\jkerssemakers\My Documents\0JK_Art_Recent\2014 Tablet InkScape';
initval.outpath='D:\jkerssemakers\My Documents\0JK Art Recent\Output\';
initval.artpaths={  'D:\jkerssemakers\My Documents\0JK Art Recent\';
            'D:\jkerssemakers\My Documents\0JK Art Archive\'};
mkdir(initval.outpath); 

disp('start scan....');
     
        for i=1:2 %for main  art directories
            p = genpath(char(initval.artpaths(i))); 
            %String cotaining all (sub)dirs
            lp=length(p);
            cnt=0;
            oldi=1; nwi=oldi;
            while cnt<lp  %separate out directory names
                cnt=cnt+1;
                nwi=nwi+1;
                str=char(p(cnt));
                if strcmp(str,';')  %This is one directory name
                   dirnm=p(oldi:nwi-2);
                   if do_singledir, 
                       dirnm=initval.singledir;
                       cnt=lp;
                   end
                   cd(dirnm); 
                   
                   %check if the file 'Art_CatalogThisDir.txt' exists
                   art = exist('Art_CatalogThisDir.txt','file');
                   if art,
                       textlbl=textread('Art_CatalogThisDir.txt', '%c')';
                       if isempty(textlbl), rename_it=0; 
                       else rename_it=1; end
                       dum=CopyLocalFilesToCommon(initval,rename_it,'*.tif');
                       dum=CopyLocalFilesToCommon(initval,rename_it,'*.jpg');
                       dum=CopyLocalFilesToCommon(initval,rename_it,'*.png');
                   end
                   oldi=nwi;
                end
            end
        end
    
    function dum=CopyLocalFilesToCommon(initval,rename_it,filtype)
    %This function take local *.jpg files, corrects their names if needed,
    %and copies them to one common directory 
        FilNames=dir(filtype);
        countit=0;
        cat_info=textread('Art_CatalogThisDir.txt', '%s', 'delimiter', '\n', ...
                                'whitespace', '');
        dum=1; 
        lff=length(FilNames);
        
        %for j=1:min(lff,1) %length(FilNames)
        for j=1:lff %length(FilNames)   
        %c=length(FilNames)-j+1;
        FileName=FilNames(j).name ;
        lf=length(FileName);
        outim=imread(FileName);
        if rename_it
                % 1994
                % 12
                % 31 
                % Tekenles Groningen
                % 1 uselabel
                % 5 skipstart
                % 0 skipend  (ex. extension)

                  yr=(char(cat_info(1)));
                  mm=(char(cat_info(2)));
                  dd=(char(cat_info(3)));
                  catlabel=char(cat_info(4));
                  tt1=char(cat_info(5)); useoriname=str2num(tt1(1));
                  tt2=char(cat_info(6)); skipstart=str2num(tt2(1)); %skiporifilname, if 0, don't use it 
                  tt3=char(cat_info(7)); skipend=str2num(tt3(1)); %skiporifilname
                  if useoriname  %use ori name
                      filnam=FileName(1:lf-4);
                  else           %build name using label
                      if skipstart==0
                          filnam=strcat(yr,'_',mm,'_',dd, ' ', catlabel,'_', num2str(j,'%03.0f'));
                      else
                          filnam=strcat(yr,'_',mm,'_',dd, ' ', catlabel, '_', FileName(skipstart:lf-4-skipend));
                      end
                  end
                  
        else
            filnam=FileName(1:lf-4); 
        end
            countit=countit+1;
            outnam=strcat(filnam,'_copy.jpg');
            disp(countit) , disp(outnam)
            outname=strcat(initval.outpath,outnam);
        if initval.savethem
            imwrite(outim, outname, 'jpg');
        end
        end
  
          
        
        
        
        