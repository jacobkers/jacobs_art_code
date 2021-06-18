function DB040_theme_collector
%this function builds a placelist of images from
%1) 'themelist': stories by label 'Ctx'
%2) art belonging to that story 'A'
%3) locations per artwok ('L', direct name link)
%4) easel  or other 'bouwsel' per artwork ('B')
%5) extras per related project ('P')

%it outputs a raw order of images
%with name & location and type (A,L,B,P)

themelist=[{'Zut20'}];
searchdir=[1];  %to quickly search in recent or archive
L_th=length(themelist);

%% 1) get artwork links
close all;
DB_pth='C:\Users\jkerssemakers\Dropbox\JK_Art_recent\2021_ArtDataBaseWebsite\';
DB_xls='Jacob KerssemakersArtDatabase.xlsx';  %source database
[catnumbers,catstrings]=xlsread(strcat(DB_pth,DB_xls));
 [~, ~,entries]=fetch_entries(catnumbers,catstrings);

 %% 2) walk the themes
for ii=1:L_th
ctx=char(themelist{1});
story_txt=[ctx '.txt'];
story_dir=searchdir(ii);
switch story_dir
    case 1, ImageSourcePath=swap_path('Dropbox\JK_Art_recent\');
    case 2, ImageSourcePath=swap_path('Dropbox\JK_Art_archive\');
end
story_source=Scroll_ImageDirs(ImageSourcePath,story_txt);

story_artidx=find((strcmp(entries.Context,ctx)));
story_art=entries.FileNames(story_artidx);
story_easels=unique(entries.Easel(story_artidx));

%to do: fetch location pics via story_art
%to do: write line by line (manualmaker style)
%to do: save placelist to pass to photoprint
dum=1;
end
dum=1;
