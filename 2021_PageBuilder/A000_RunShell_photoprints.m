function A000_RunShell_photoprints
%run all main programns in specified order
switch 12
    case 0, catname='ManualDir'; %use manual dir & DB_list 
    case 1, catname='Zutphen';  %use DB dir & DB_list 
    case 2, catname='Kenia';  %use DB dir & DB_list     
    case 3, catname='Quicknotes';
    case 4, catname='Den Haag';
    case 5, catname='Reis';  %check unique places
    case 6, catname='Panorama';  %3 and higher
    case 7, catname='Multilanes';  %3 and higher             
    case 8, catname='All';  %check unique places
    case 9, catname='All_34';  %reject bad and below-average ones
    case 10,catname='All_4SQ';  %good ones & sold & quicknotes
    case 11,catname='DB040_Book_Klad';  %quick check
    case 12,catname='DB040_Book_All';  %first book!
    case 13,catname='DB040_Book_Quick';  %sketches tryout
end
initval=A001_Get_initvals(catname);
%1) run first ''A000_Pre_VerhalenVerzamelaar'' to re-load the properties of
%stories as listed in the excel (colors etc.)
%2) if using identical imagelist, skip overwriting the 'ImageProps':
overwrite_improps=0;  
if 0, A002_getCatalogue(initval,overwrite_improps);end
if 0, A003_Get_IM_Props(initval); end  %slow
if 0, A004_Get_DB_Props_tune_IM_Props(initval); end
if 1, A010_FotoPrintMaker_RandomPicWalker(initval); end