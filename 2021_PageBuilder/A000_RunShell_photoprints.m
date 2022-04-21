function A000_RunShell_photoprints
%run all main programns in specified order
switch 1
    case 1
        CatName='Book_Klad';  %quick check
        versionname='Catalogus Klad';
    case 2
        CatName='Book_All';  %first book!
        versionname='Catalogus 0.0.test';
    case 3
        CatName='Zutphen'; %
        versionname='Zutphen';
end
initval=A001_Get_initvals(CatName,versionname);

%% refresh source texts
if 0, Box_texten_split_and_save; end
if 0, Context_texten_split_and_save; end
 
overwrite_improps=1; %skip if using identical imagelist
%% story and graphics
if 0, A000_Pre_VerhalenVerzamelaar(initval); end
if 0, A002_getCatalogue(initval,overwrite_improps);end
if 0, A003_Get_IM_Props(initval); end  %slow
if 0, A004_Get_DB_Props_tune_IM_Props(initval); end
if 1, last_saved_path=A010_FotoPrintMaker_RandomPicWalker(initval); end
if 1, A100_Post_VerhalenVerzamelaar_Latex(last_saved_path,initval); end