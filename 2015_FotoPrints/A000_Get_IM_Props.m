function A000_Get_IM_Props(initval)
%this function checks image files in a directory, and collects properties
%for later use
%output: [filcode_a filcode_b w h  Av_red Av_gre Av_blu]'
%output: [idx filcode_a filcode_b #lanes width height Av_red Av_gre Av_blu aspectratios selector ]'

%Jacob 20-1-2007/21 ----------------------------------

%add fetch_entries here
%% get detailed info from general database
[catnumbers,catstrings]=xlsread(strcat(initval.DB_inpath,'Jacob KerssemakersArtDatabase.xlsx'));
[~, ~,all_entries]=fetch_entries(catnumbers,catstrings);

%two options to get the names:
cur_code_pth=pwd; 
if strcmp(initval.catalogue, 'ManualDir')   %raw mode: read all in buffer dir    
    cd(initval.inpath);  %go to image directory
    names_struct=dir('*.*g');
    NameList=cell(length(names_struct),1);
    for nmi=1:length(names_struct)
        NameList{nmi,1}=names_struct(nmi).name;
    end
    cd(cur_code_pth);
else %use DB
    NameList=getCatalogue(initval.catalogue,all_entries);
end

%'names' is the list as it came from the catalogue
%'proplist' is associated image properties
fils=min([initval.shortset length(NameList)]);
NameList=NameList(1:fils);
               
IM_props.names=NameList;
                              
%% get non-DB 'IM' properties
for imno=1:fils
    FileName=NameList{imno};         %Get file&dir
    DirName=initval.inpath;       
    NameList{imno}=FileName;
    im=double(imread([DirName, FileName]));
    [hh,ww,dd]=size(im);
    Av_red=mean(mean(im(:,:,1)));
    Lo_red=min(min(im(:,:,1)));
    Hi_red=max(max(im(:,:,1)));

    if dd>1
        Av_gre=mean(mean(im(:,:,2)));
        Lo_gre=min(min(im(:,:,2)));
        Hi_gre=max(max(im(:,:,2)));

        Av_blu=mean(mean(im(:,:,3)));
        Lo_blu=min(min(im(:,:,3)));
        Hi_blu=max(max(im(:,:,3)));
    else
        Av_gre=Av_red; Lo_gre=Lo_red; Hi_gre=Hi_red;
        Av_blu=Av_red; Lo_blu=Lo_red; Hi_blu=Hi_red;
    end
    hue=mean([Av_red Av_gre Av_blu]');
 
    IM_props.cat_index(imno,1)=imno;
    IM_props.widths(imno,1)=ww;
    IM_props.heights(imno,1)=hh;
    IM_props.aspectratios(imno,1)=ww/hh;
        
    IM_props.Red(imno,1)=Av_red;
    IM_props.Blue(imno,1)=Av_blu;
    IM_props.Green(imno,1)=Av_gre;   
    IM_props.Hue(imno,1)=hue;
    IM_props.Red_Lo(imno,1)=Lo_red;
    IM_props.Green_Lo(imno,1)=Lo_gre;
    IM_props.Blue_Lo(imno,1)=Lo_blu;
    IM_props.Red_Hi(imno,1)=Hi_red; 
    IM_props.Green_Hi(imno,1)=Hi_gre;
    IM_props.Blue_Hi(imno,1)=Hi_blu;
    
    clear im;
    msg=strcat('file ', int2str(imno), ' from ',int2str(fils)); disp(msg);
end

cd(initval.outpath);
save('ImageProps.mat','NameList','IM_props');
dt = datestr(now, 'yyyy_mm_dd');
timestamp=datestr(now, 'HHMMSS');
%copy for backup 
save(['ImageProps_backup_',num2str(fils) ,'ims_date',timestamp, '.mat'],'NameList','IM_props','dt');
cd(cur_code_pth); 
disp('IM_done');
   
function NameList=getCatalogue(catname,entries)
 switch catname
 case 'Zutphen',   row_candidates=find(strcmp(entries.Place,'Zutphen'));
 case 'Ierland',   row_candidates=find(strcmp(entries.Place,'Ireland')); 
 case 'Kenia',     row_candidates=find(strcmp(entries.Place,'Kenia'));
 case 'Quicknotes',row_candidates=find(strcmp(entries.Type,'quicknotes'));
 case 'Den Haag',   row_candidates=find(...
         strcmp(entries.Place,'Den Haag')&(entries.Ranking>2));
 case 'All',       row_candidates=(1:length(entries.Place))';
 case 'All_234',   row_candidates=find((entries.Ranking>1));
 case 'All_4SQ',    row_candidates=find(...
     (strcmp(entries.Type,'quicknotes')&(entries.Ranking>2))|...
      strcmp(entries.Sold,'y')|...      %sold ones
     (entries.Ranking>3));              %really good ones
 case 'panorama',  row_candidates=find(strcmp(entries.Type,'panorama')&...
                                             (entries.Ranking>2));
 case 'ManualDir', row_candidates=(1:length(entries.Place))';
 case 'Kustlijn',  places=[
    {'Bloemendaal'   }
    {'Boston'        }
    {'Cannes'        }
    {'De Kaag'       }
    {'Kenia'         }
    {'IJmuiden'      }
    {'Iceland'       }
    {'Ireland'       }
    {'Istanbul'      }
    {'Katwijk'       }
    {'Kenia'         }
    {'Lanzarote'     }
    {'Marker Wadden' }
    {'Muiden'        }
    {'Nieuwkoop'     }
    {'Noordwijk'     }
    {'Noordzee'      }
    {'Marokko'       }    
    {'San Sebastian' }
    {'Scheveningen'  }
    {'Scilly'        }
    {'Zandvoort'     }
    {'FrankrijkKust' }
    {'The Gambia'    }
    {'Zeeland'       }];     
    row_candidates=find(...
        ismember(entries.Place, places)&&(entries.Ranking>2.5));  %screened
 end
NameList=entries.FileNames(row_candidates);
dum=1;
 

    



