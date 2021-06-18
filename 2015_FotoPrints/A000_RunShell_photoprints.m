function A000_RunShell_photoprints
%run all main programns in specified order
switch 7
    case 0, catname='ManualDir'; %use manual dir & DB_list 
    case 1, catname='Zutphen';  %use DB dir & DB_list
    case 2, catname='Ierland'; 
    case 3, catname='Kenia'; 
    case 4, catname='Quicknotes';
    case 6, catname='Den Haag';
    case 7, catname='Reis';  %check unique places
    case 8, catname='All';  %check unique places
    case 9, catname='All_34';  %reject bad and below-average ones
    case 10,catname='All_4SQ';  %good ones & sold & quicknotes
    case 11,catname='Panorama';  %3 and higher
    case 12,catname='Multilanes';  %3 and higher
        
end
initval=A001_Get_initvals(catname);
if 0, A002_getCatalogue(initval);end
if 0, A003_Get_IM_Props(initval); end  %slow
if 0, A004_Get_DB_Props_tune_IM_Props(initval); end
if 1, A010_FotoPrintMaker_RandomPicWalker(initval); end