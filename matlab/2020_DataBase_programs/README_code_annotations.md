README_details_Jacob_Art_2020_DataBase_programs_March_22_2023_11_36
__________________________________________________________
This text lists all annotated comment sections in the code from this directory.   
Order of listing:
* main: project-specific shell programs
* secondary: project-specific sub-programs
* tools: small general-use sub-functions
* favorite tools
_________________________________________________________
       
 
# Function list
 
________________
## Main analysis:
 
* DB0251_Enhance_Resave_WorkSelection
* DB025_Rankworks
* DB030_ReadWriteDataBase_AddCols
* DB032_readwrite_dataBase_add_clicked_names
* DB033_NameCorrector
 
________________
## Sub analysis:
 
 
________________
## Tools:
 
* Get_ClickRanking
* Get_ClickList
* P_Color
 
________________
## Favorite tools:
 
 
# Full description
 
________________
## Main analysis:
 
 
keyword-selection of  works
Summary: his function reads my full art database; loads an image from one year; finds the
corresponding row;  write  results to
command line
Input: images, excel database
Output: command line: index&ranking, to be pasted to buffer excel
References: Jacob Kers 2017 
 
Name: DB0251_Enhance_Resave_WorkSelection
 
Parameters in: no input
 
Parameters out: no output
 
code reference:DB0251_Enhance_Resave_WorkSelection line:2
__________________________________________________________ 
 
 
Click-ranking of works
Summary: his function reads my full art database; loads an image from one year; finds the
corresponding row; perform a ranking action; write ranking results to
command line
Approach: rank by cursor: leftmost in picture=0 (bad); right most  is 100
(good)
Input: images, excel database
Output: command line: index&ranking, to be pasted to buffer excel
References: Jacob Kers 2017 
 
Name: DB025_Rankworks
 
Parameters in: no input
 
Parameters out: no output
 
code reference:DB025_Rankworks line:2
__________________________________________________________ 
 
 
Click-ranking of database-categorized works
Summary: his function reads my full art database and writes is as a dated
copy with possibly some column additions or changes
Input: images, excel database
Output: command line: index&ranking, to be pasted to buffer excel
References: Jacob Kers 2017 
 
Name: DB030_ReadWriteDataBase_AddCols
 
Parameters in: no input
 
Parameters out: no output
 
code reference:DB030_ReadWriteDataBase_AddCols line:2
__________________________________________________________ 
 
 
Click-ranking of database-categorized works
Summary: his function reads my full art database and writes is as a dated
copy with possibly some column additions or changes
Input: images, excel database
Output: command line: index&ranking, to be pasted to buffer excel
References: Jacob Kers 2017 
 
Name: DB032_readwrite_dataBase_add_clicked_names
 
Parameters in: no input
 
Parameters out: no output
 
code reference:DB032_readwrite_dataBase_add_clicked_names line:2
__________________________________________________________ 
 
 
batch rename works
1) copy the full DB.xlsx, add a column NEW NAME and change fields at wish
2) copy the art directory as safety buffer; check consistency
3  perform renameing
4 check DB and Dir consistency with new column
5 if all okay, rename
Summary: his function reads my full art database and writes is as a dated
copy with possibly some column additions or changes
Input: images, excel database
Output: command line: index&ranking, to be pasted to buffer excel
References: Jacob Kers 2017 
 
Name: DB033_NameCorrector
 
Parameters in: no input
 
Parameters out: no output
 
code reference:DB033_NameCorrector line:2
__________________________________________________________ 
 
 
________________
## Sub analysis:
 
 
________________
## Tools:
 
 
read a click-ranked table of file index and rank; build a column from
these. empty elements are left at 0
Note that re-ranking overrrules earlier occurences of same entry
 
Name: Get_ClickRanking
 
Parameters in: InPath,ValuesIN_num
 
Parameters out: RankingCol,Fit2ShowCol,MisCatCol
 
code reference:DB030_ReadWriteDataBase_AddCols line:145
__________________________________________________________ 
 
 
read a clicked namelist ; build a column from
these. empty elements are left at 0
Note that re-ranking overrrules earlier occurences of same entry
 
Name: Get_ClickList
 
Parameters in: bookpath,FileNames
 
Parameters out:  click_col
 
code reference:DB032_readwrite_dataBase_add_clicked_names line:87
__________________________________________________________ 
 
 
Title: crosshair clicking workaround
Summary: This function presents a workaround for the extremely annoying matlab bug:
fail to refresh corsor crosshairs in 'pcolor' plots
Approach: tranform matrix to image and use image commands. Note: click
coordinates are in amge pixels, use input width and height to back-correct. 
Input:matrix,show width,show height, colormap
Output: none
References: JWJK 2012 or so
 
Name: P_Color
 
Parameters in: matrix,wo,ho, colmap
 
Parameters out:  dum
 
code reference:P_Color line:2
__________________________________________________________ 
 
 
________________
## Favorite tools:
 
 
# Summary
Matlab code associated with project:C:\Users\jkerssemakers\Dropbox\JK_Art_recent\Continuous\matlab_art\2020_DataBase_programs\
 
Generated by Jacobs_Matlab_ManualMaker; date:March_22_2023_11_36
 
Run from local dir: C:\Users\jkerssemakers\Dropbox\JK_Art_recent\Continuous\matlab_art\tools
* number of searched characters:188980
* number of searched code lines:7044
* number of searched functions:104
* number of included descriptions:8
 
__________________________________________________________
