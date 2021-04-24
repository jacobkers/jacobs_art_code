function A000_RunShell_photoprints
%run all main programns in specified order

switch 0
    case 0, catname='ManualDir'; %use manual dir & DB_list 
    case 1, catname='Zutphen';  %use DB dir & DB_list
    case 2, catname='Ierland'; 
    case 3, catname='Kenia'; 
    case 4, catname='Quicknotes'; 
        
end

initval=A002_Get_initvals(catname);

if 0, A000_Get_Props(initval); end
if 1, A010_FotoPrintMaker_RandomPicWalker(initval); end
if 0, A020_Build_picture_from_pre_madelist(initval); end