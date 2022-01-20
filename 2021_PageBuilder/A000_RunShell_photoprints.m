function A000_RunShell_photoprints
%run all main programns in specified order
switch 2
    case 1,CatName='Book_Klad';  %quick check
    case 2,CatName='Book_All';  %first book!
    case 3,CatName='Book_Default'; %
end
initval=A001_Get_initvals(CatName);
%1) run first ''A000_Pre_VerhalenVerzamelaar'' to re-load the properties of
%stories as listed in the excel (colors etc.)
%2) if using identical imagelist, skip overwriting the 'ImageProps':
overwrite_improps=1;  
if 1, A000_Pre_VerhalenVerzamelaar(CatName); end
if 1, A002_getCatalogue(initval,overwrite_improps);end
if 1, A003_Get_IM_Props(initval); end  %slow
if 1, A004_Get_DB_Props_tune_IM_Props(initval); end
if 1, last_saved_path=A010_FotoPrintMaker_RandomPicWalker(initval); end
if 1, A100_Post_VerhalenVerzamelaar_Latex(last_saved_path,initval); end