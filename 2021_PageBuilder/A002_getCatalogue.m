function A002_getCatalogue(initval, overwrite_Im_props)
%Build Catalogue, based on choice criteria.
%Output is a strict list of names of pictures that need to be charted and
%placed

catname=initval.cataloguename;

%add fetch_entries hereo
%% get detailed info from general database
[catnumbers,catstrings]=xlsread(strcat(swap_path(initval.DB_inpath),'Jacob KerssemakersArtDatabase.xlsx'));
[~, ~,entries]=fetch_entries_book_art(catnumbers,catstrings,initval);

%options to get the artwork names:

switch initval.collect.collector
    case 'type_Man',     [NameList,DirList,TypeList]=get_Manual(initval);          
    case 'type_All'  ,   [NameList,DirList,TypeList]=get_All(catname,entries,initval);  
    case 'type_General', [NameList,DirList,TypeList]=get_General(catname,entries,initval);
    case 'type_Book',    [NameList,DirList,TypeList,OtherLists]=get_Book(catname);  
        %note that this one loads pre-collected entries          
end

%shorten selection

if initval.shortset<length(NameList)
    NameList=NameList(1:initval.shortset);
    DirList=DirList(1:initval.shortset);
    TypeList=TypeList(1:initval.shortset);
    OtherLists=structAdapt(OtherLists, 1:initval.shortset);
end

% save the file sources for later use
if overwrite_Im_props
    save([initval.outpath, 'ImageProps.mat'],'NameList', 'DirList', 'TypeList');
else
    save([initval.outpath, 'ImageProps.mat'],'NameList', 'DirList', 'TypeList', '-append');
end
if exist('OtherLists') 
    save([initval.outpath,'ImageProps.mat'], 'OtherLists', '-append'); 
end


function [NameList,DirList,TypeList]=get_All(catname,entries,initval)
     switch catname
         case 'All',       row_candidates=(1:length(entries.Place))';
         case 'All_34',    row_candidates=find((entries.Ranking>2));    
         case 'All_4SQ',   row_candidates=find(...
                         (strcmp(entries.Type,'quicknotes')&(entries.Ranking>2))|...
                          strcmp(entries.Sold,'y')|...      %sold ones
                         (entries.Ranking>3));              %really good ones
     end 
     NameList=entries.FileNames(row_candidates);
     LN=length(NameList);
    DirList=repmat([{initval.inpath}],LN,1);
    TypeList=repmat([{'A'}],LN,1);  %all art pics
     
 function [NameList,DirList,TypeList]=get_Manual(initval)
    %raw mode: read all in buffer dir 
    cur_code_pth=pwd;
    cd(initval.inpath);  %go to image directory
    names_struct=dir('*.*g');
    cd(cur_code_pth);
    NameList=cell(length(names_struct),1);
    for nmi=1:length(names_struct)
        NameList{nmi,1}=names_struct(nmi).name;        
    end   
    LN=length(NameList);
    DirList=repmat([{initval.inpath}],LN,1);
    TypeList=repmat([{'A'}],LN,1);  %all art pics
    
 function [NameList,DirList,TypeList,OtherLists]=get_Book(catname) 
     bookdir=swap_path('\Dropbox\JK_Art_recent\Continuous\matlab_art_output\2021_Verhalen\');
     load([bookdir, catname, '.mat'],'NameList','DirList','TypeList','OtherLists'); %add a reader here
dum=1;
        
      
 function [NameList,DirList,TypeList]=get_General(catname,entries,initval)
        %use DB properties   
             switch catname
                 case 'Zutphen',   row_candidates=find(strcmp(entries.Place,'Zutphen'));
                 case 'Ierland',   row_candidates=find(strcmp(entries.Place,'Ireland')); 
                 case 'Kenia',     row_candidates=find(strcmp(entries.Place,'Kenia'));
                 case 'Quicknotes',row_candidates=find(strcmp(entries.Type,'quicknotes'));                 
                 case 'Den Haag',  row_candidates=find(...
                         strcmp(entries.Place,'Den Haag')&(entries.Ranking>2));         
              case 'Panorama',  row_candidates=find(strcmp(entries.Type,'panorama')&...
                                                         (entries.Ranking>2));
             case 'Multilanes',row_candidates=find(entries.Lanes>1&(entries.Ranking>2));
             case 'ManualDir', row_candidates=(1:length(entries.Place))';
             case 'Reis'  %kusten & alle goede panos
                 places=[...
            {'Alphen'        } ;   {'Amsterdam'     };    {'Apeldoorn'     }
            {'Arnhem'        } ;   {'Bad Bentheim'  };    {'Belgie'        }
            {'Berlijn'       };    {'Bloemendaal'   };     {'Boston'       }
            {'Cannes'        }
            {'De Kaag'       }
            {'De Lutte'      }
            {'Delft'         }
            {'Den Haag'      }
            {'Diemen'        }
            {'Dresden'       }
            {'Duivendrecht'  }
            {'Eemdijk'       }
            {'Engeland'      }
            {'Frankrijk'     }
            {'FrankrijkKust' }
            {'Groningen'     }
            {'Haarlem'       }
            {'IJmuiden'      }
            {'Iceland'       }
            {'Ireland'       }
            {'Istanbul'      }
            {'Katwijk'       }
            {'Kenia'         }
            {'Lanzarote'     }
            {'Leiden'        }
            {'Magritte'      }
            {'Marker Wadden' }
            {'Marokko'       }
            {'Middenweg'     }
            {'Montreal'      }
            {'Muiden'        }
            {'Nederhorst'    }
            {'Nederland'     }
            {'Nieuwkoop'     }
            {'Noorden'       }
            {'Noordwijk'     }
            {'Noordzee'      }
            {'Oxford'        }
            {'Penzance'      }
            {'Portugal'      }
            {'Rijswijk'      }
            {'Roemenie'      }
            {'Romania'       }
            {'Rotterdam'     }
            {'San Sebastian' }
            {'Scheveningen'  }
            {'Schiphol'      }
            {'Scilly'        }
            {'Sicily'        }
            {'Spain'         }
            {'The Gambia'    }
            {'Togo'          }
            {'UK'            }
            {'Utrecht'       }
            {'Veluwe'        }
            {'Voorhout'      }
            {'Warmond'       }
            {'Weesp'         }
            {'Zandvoort'     }
            {'Zeeland'       }
            {'Zelhem'        }
            {'Zutphen'       }];     
                row_candidates=find(...
                    (ismember(entries.Place, places)&(entries.Ranking>3))|...
                    (strcmp(entries.Type,'quicknotes')&(entries.Ranking>2))|...
                    (strcmp(entries.Type,'panorama')&(entries.Ranking>2))|...
                    (strcmp(entries.Type,'assembly')&(entries.Ranking>2))|...  
                    (strcmp(entries.Type,'tableau') &(entries.Ranking>2))|...
                    (strcmp(entries.Type,'sections')&(entries.Ranking>2)));
             end   
             %optional crop
             LN=min([initval.shortset length(row_candidates)]);
             NameList=entries.FileNames(row_candidates(1:LN));
             DirList=repmat([{initval.inpath}],LN,1);
             TypeList=repmat([{'A'}],LN,1);  %all art pics
 