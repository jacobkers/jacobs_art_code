function pic_list=Scroll_ImageDirs(impth,templatestring)
     %This function generates a list of full_pathfilenames containing the right
     %string
     %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    %disp('start scan....');
    filprops=[];
    progdir=pwd;
    foundmatches=0;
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
            FilNames=dir(templatestring);
            lm=length(FilNames);          
            for j=1:lm 
                foundmatches=foundmatches+1;
                filcount=filcount+1;
                pic_list(filcount).dirname=dirnm;
                pic_list(filcount).filname=FilNames(j).name ;      
            end
            oldi=nwi;
            cd(progdir);
        end  
    end  
    if foundmatches==0
        pic_list=[];
    end