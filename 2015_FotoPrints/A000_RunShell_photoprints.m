function A000_RunShell_photoprints
%run all main programns in specified order

catname='ManualDir';  %load from non-DB directory (classic option)
%catname='Zutphen';  %load from non-DB directory (classic option)

initval=A002_Get_initvals(catname);

if 0, A000_Get_Props(initval); end
if 1, A010_FotoPrintMaker_RandomPicWalker(initval); end
if 1, A020_Build_picture_from_pre_madelist(initval); end