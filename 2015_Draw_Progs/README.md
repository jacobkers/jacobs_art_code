Jacob’s Matlab programs for handling images of drawings


User sequence to make a mapped image, in order of use
1,133  23/01/07  Get_Props.m
reads a directory, get properties like size etc. of each image; save summary (only once needed);
       
7,667  22/01/07  Get_Areas.m
Performs 2D stepfit on image, user sets end result. Saves summary.
 2,777  24/01/07  MatchImage2Area.m
uses 2D-stepfitted image info and info from images in directory to find proper matches of images to area. Saves ‘recipe of what to do with each image
 
4,771  24/01/07  PasteImage2Area.m
Uses the recipe to do the actual resizing (no saving yet); shows the result as image-matched overlay on original image.
 
Website ordering programs
3,566  21/01/07  Metsel.m
Displays a fake website, allows user to place pictures within borders. Programs then resizes & saves the images with easy-upload code names.

4,008  16/01/07  Metsel_Auto.m
Displays a fake website, places pictures found in a directory within borders according to some pre-set pattern. Programs also resizes & saves the images with easy-upload code names.

825  21/01/07  Resize_allFiles.m
Resizes all files in a directory to fit in a certain frame (say, maximal width, height).

754	07/01/07  Resize_ManualSelect.m
Resizes user-selected files in a directory to fit in a certain frame (say, maximal width, height).

534  06/01/07  Resize_im.m
Simple stub that activates either Resize_manualSelect or Resize_auto. 

Lib functions
532  06/01/07  Scale_it.m
lib function that resizes image to fit in XY borders, no deformation. 

 2,178  23/01/07  Split_it.m
lib function that determines how an image can best be splitted.

           252  06/01/07  Get_file.m
lib function: Gets a file
 
           277  06/01/07  Get_points.m
lib function: Reads two XY coordinates from existing figure
 Other programs
4,242  05/03/06  Correct_rectangle.m
Adjust perspective on a part of an image, saves result (note: Gimp does it too)

