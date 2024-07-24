# Catalogue
This code produces my  full artwork plus stories into an Overleaf-compatible text plus imagery collection.
current version under construction: 0.0.7. See "Boekversies geprint.xlsx" for all printed versions
Jacob 2023

	
# Step by step

A) Text and imagery updates:
----------------------------------
1) Update 
* all 'Works'
* all 'Lokaties'
* consider new cartoons
2) prepare text
* Go 2021_PageBuilder\Book_texts: 
* edit in one of the two Word files (Box or Context); 
	-follow example formats precisely! 
	-Marks: limit is 3.0 for use
* copy this word text to the txt file with the same name.
3) export all stories to separate .txt files
* open A000_RunShell_photoprints.m
* Run Box_texten_split_and_save.m or Context_texten_split_and_save.m
	-Exports all stories to separate txt files
	-Exports an excel with overview
	-note: you might have to run it a few times to get 'rmdir' and 'diary' working

 B) Database excels
-----------------------------------------
3) update TOC [??]
* update Jacob Kerssemakers Verhalen overzicht (if necessary)
	- copy an Excel sheet from 'Book_all'
	- add an 'x' for chapters not in use
4) update database artwork
* update Jacob KerssemakersArtDatabase.xlsx or Jacob KerssemakersExtrasDataBase.xlsx (if necessary)
* you may use the page-clicker to mass-adjust properties [DB031_click_an_art_page] 
* DB012_Check_DataBase_Consistency.m to make sure DB is matching with Works


C) Main run
-----------------------------------------
5) Build the new book: re-open A000_RunShell_photoprints.m
* Run the rest
	-don't forget to update the versionname (top in shell)
	-latest count: ~5700 (V0.0.7, 7-4-2022)

NB: layout: 
even links, oneven rechts;
nieuw hoofdstuk rechts (oneven)

D) Overleaf
------------------------------------------------
6) upload the new pages to Overleaf, just overwrite the old version
7) build pdf: *copy 'Latex' text file to overleaf, 
8) do fine-editing (repeat same edits in Word files for next time)

# checklist voor V0.0.7:
---------------------------- 
-juiste versie overal? 
-wordfiles doorgezet naar text?
-spelling alles?
-check naambar onderaan?
-schutblad?
 
# Info layout
over Beeld-text balans
V0.0.6 (merged layout)
1700 werken, 98 pagina's --> gem. 170 werken per pagina
200+ verhalen, 30 pgina's --> gem. 7 verhalen per pagina


# ideeen
------------------------
"Card"-project
order 50-100 unieke kaarten, A4 in box.
layout:
- use same thematic structure (and catalogue pages)
- debug the pre-masking
text:
- list stories in order of appearance until page is full (count words) 
- ~10 per two-column page --> 500 stories is mogelijk
- reserve a fixed mini-colofon end-of-page (plus QR?)
		
## "Foliant": 
-25 pages, 
- solos?

## Catalogue merged print (v0.0.6) 
- serie versie, one pdf
- portable version	
## Catalogue unica 
- plan modifications v0.0.-nxt: see excel

