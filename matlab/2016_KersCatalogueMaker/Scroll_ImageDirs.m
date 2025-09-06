function pic_list=Scroll_ImageDirs(startpath,filestring)
     %This function generates a list of full_pathfilenames containing the right
     %string. Jacob Kers 2016
    if nargin <2
        startpath='D:\jkerssemakers\My Documents\JK Art Archive\Art_Images 2016 and before\';
        filestring='*.jpg*';  %post-1999 art images
    end
    pic_list=struct('dirname',[],'filname',[]);
    filprops=[];
    progdir=pwd;
    foundmatches=0;
    impth=strcat(startpath);
    p = genpath(char(impth)); 
    %String cotaining all (sub)dirs
    lp=length(p);
    dircount=0;
    filcount=0;
    oldi=1; nwi=oldi;
    while dircount<lp                        %separate out directory names
        dircount=dircount+1;
        nwi=nwi+1;       
        str=char(p(dircount));
        if strcmp(str,';')              %This is one directory name
            dirnm=p(oldi:nwi-2);
            cd(dirnm);                       %read the proper file names in this directory
            FilNames=dir(filestring);
            lm=length(FilNames);          
            for j=1:lm 
                filcount=filcount+1;
                pic_list(filcount).dirname=dirnm;
                pic_list(filcount).filname=FilNames(j).name ;      
            end
            oldi=nwi;
            cd(progdir);
        end  
    end  