function A002_getCatalogue(initval)
%Build Catalogue, based on choice criteria

catname=initval.catalogue;

%add fetch_entries here
%% get detailed info from general database
[catnumbers,catstrings]=xlsread(strcat(initval.DB_inpath,'Jacob KerssemakersArtDatabase.xlsx'));
[~, ~,entries]=fetch_entries(catnumbers,catstrings);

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
     switch catname
     case 'Zutphen',   row_candidates=find(strcmp(entries.Place,'Zutphen'));
     case 'Ierland',   row_candidates=find(strcmp(entries.Place,'Ireland')); 
     case 'Kenia',     row_candidates=find(strcmp(entries.Place,'Kenia'));
     case 'Quicknotes',row_candidates=find(strcmp(entries.Type,'quicknotes'));
     case 'All',       row_candidates=(1:length(entries.Place))';
     case 'All_34',    row_candidates=find((entries.Ranking>2));         
     case 'Den Haag',  row_candidates=find(...
             strcmp(entries.Place,'Den Haag')&(entries.Ranking>2));
     case 'All_4SQ',   row_candidates=find(...
         (strcmp(entries.Type,'quicknotes')&(entries.Ranking>2))|...
          strcmp(entries.Sold,'y')|...      %sold ones
         (entries.Ranking>3));              %really good ones
     case 'Panorama',  row_candidates=find(strcmp(entries.Type,'panorama')&...
                                                 (entries.Ranking>2));
     case 'Multilanes',row_candidates=find(entries.Lanes>1&(entries.Ranking>2));
     case 'ManualDir', row_candidates=(1:length(entries.Place))';
     case 'Reis'  %kusten & alle goede panos
         places=[...
    {'Alphen'        }
    {'Amsterdam'     }
    {'Apeldoorn'     }
    {'Arnhem'        }
    {'Bad Bentheim'  }
    {'Belgie'        }
    {'Berlijn'       }
    {'Bloemendaal'   }
    {'Boston'        }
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
    NameList=entries.FileNames(row_candidates);
end

save([initval.outpath, 'ImageProps.mat'],'NameList');
 