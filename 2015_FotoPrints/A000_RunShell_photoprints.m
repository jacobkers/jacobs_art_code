function A000_RunShell_photoprints
%run all main programns in specified order
switch 7
    case 0, catname='ManualDir'; %use manual dir & DB_list 
    case 1, catname='Zutphen';  %use DB dir & DB_list
    case 2, catname='Ierland'; 
    case 3, catname='Kenia'; 
    case 4, catname='Quicknotes';
    case 5, catname='Katwijk';
    case 6, catname='Noordwijk';
    case 7, catname='Kustlijn';  %check unique places
    case 8, catname='All';  %check unique places
    case 9, catname='All_234';  %rejct bad ones
    case 10,catname='All_4SQ';  %good ones & sold & quicknotes
    case 11,catname='All_4SQ';  %good ones & sold & quicknotes
        
end
initval=A002_Get_initvals(catname);

if 1, A000_Get_IM_Props(initval); end  %slow
if 1, A000_Get_DB_Props_tune_IM_Props(initval); end
if 1, A010_FotoPrintMaker_RandomPicWalker(initval); end