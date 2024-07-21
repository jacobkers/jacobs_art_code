function A000_RunShell_photoprints
%JWJK_A:--------------------------------------------------
%this shell runs all main programs in specified order. check below for
%manual.
%:JWJK_A:--------------------------------------------------
switch 2
    case 1
        catname='Book_Klad';  %quick check
        versionname='Catalogus Klad';
        themename='catalogue';
    case 2
        catname='Book_All';  %first book!
        versionname='Catalogus 0.0.7';
        themename='catalogue';
    case 3
        catname='Expositie'; %
        versionname='Expositie';
        themename='catalogue';  
    case 4
        catname='Book_Card';  %quick check
        versionname='Catalogus Card 0.1.0';
        themename='card'; 
end
initval=A001_Get_initvals(catname,versionname,themename);

%% refresh source texts
%requires multiple tries...
if 0, Box_texten_split_and_save; end
if 0, Context_texten_split_and_save; end
 
overwrite_improps=1; %skip if using identical imagelist
%% story and graphics
if 1
    if 0, A000_Pre_VerhalenVerzamelaar(initval); end
    if 0, A002_getCatalogue(initval,overwrite_improps);end
    if 0, A003_Get_IM_Props(initval); end  %slow
    if 1, A004_Get_DB_Props_tune_IM_Props(initval); end
    if 1, last_saved_path=A010_FotoPrintMaker_RandomPicWalker(initval); end
    if 1, A100_Post_VerhalenVerzamelaar_Latex(last_saved_path,initval); end
end
%% Manual
%JWJK_A:--------------------------------------------------
% Manual: how to make a catalogue update
% 
% 1) Text:
% ----------------------------------
% 1) prepare text
% * Go 2021_PageBuilder\Book_texts: 
% * edit in one of the two Word files (Box or Context); 
% 	-follow example formats precisely! 
% 	-Marks: limit is 3.0 for use
% * copy this word text to the txt file with the same name.
% 2) export all stories to separate txt files
% * open A000_RunShell_photoprints.m
% * Run Box_texten_split_and_save.m or Context_texten_split_and_save.m
% 	-Exports all stories to separate txt files
% 	-Exports an excel with overview
% 	-note: you might have to run it a few times to get 'rmdir' and 'diary' working
% 
%  Database excels
% -----------------------------------------
% 3)update TOC
% * update Jacob Kerssemakers Verhalen overzicht (if necessary)
% 	- copy an Excel sheet from 'Book_all'
% 	- add an 'x' for chapters not in use
% 4) update database artwork
% * update Jacob KerssemakersArtDatabase.xlsx or Jacob KerssemakersExtrasDataBase.xlsx (if necessary)
% * you may use the page-clicker to mass-adjust properties [DB031_click_an_art_page] 
% 
% 
% Main run
% -----------------------------------------
% 5) Build the new book: re-open A000_RunShell_photoprints.m
% * Run the rest
% 	-don't forget to update the versionname (top in shell)
% 	-latest count: 2226 (V0.0.5, 7-4-2022)
% 
% NB: layout: 
% even links, oneven rechts;
% nieuw hoofdstuk rechts (oneven)
% 
% Overleaf
% ------------------------------------------------
% 6) upload the new pages to Overleaf, just overwrite the old version
% 7) build pdf: *copy 'Latex' text file to overleaf, 
% 8) do fine-editing (repeat same edits in Word files for next time)
% 
%  Jacob Kerssemakers, 2018-2023
%:JWJK_A:-----------------------------------------------------
