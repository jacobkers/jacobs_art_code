function A000_RunShell_photoprints
%run all main programs in specified order
switch 2
    case 1
        catname='Book_Klad';  %quick check
        versionname='Catalogus Klad';
        themename='catalogue';
    case 2
        catname='Book_All';  %first book!
        versionname='Catalogus 0.0.6';
        themename='catalogue';
    case 3
        catname='Book_Card';  %quick check
        versionname='Catalogus Card 0.1.0';
        themename='card';
    case 4
        catname='Zutphen'; %
        versionname='Zutphen';
        themename='catalogue';   
end
initval=A001_Get_initvals(catname,versionname,themename);

%% refresh source texts
if 0, Box_texten_split_and_save; end
if 0, Context_texten_split_and_save; end
 
overwrite_improps=1; %skip if using identical imagelist
%% story and graphics
if 0, A000_Pre_VerhalenVerzamelaar(initval); end
if 0, A002_getCatalogue(initval,overwrite_improps);end
if 10, A003_Get_IM_Props(initval); end  %slow
if 1, A004_Get_DB_Props_tune_IM_Props(initval); end
if 1, last_saved_path=A010_FotoPrintMaker_RandomPicWalker(initval); end
if 1, A100_Post_VerhalenVerzamelaar_Latex(last_saved_path,initval); end