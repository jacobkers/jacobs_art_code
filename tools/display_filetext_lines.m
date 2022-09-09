function display_filetext_lines(storysource)
%this function reads in lines of a text file and displays them on the
%command line
if nargin<1, storysource=['ctx_test.txt']; end
clc
switch 3
    case 1
        ctxfile = fopen(storysource,'r','n','UTF-8');
        filecontent = fread(ctxfile, [1 inf], '*char');
        fclose(ctxfile);   
    case 2
        filecontent=textread(storysource, '%s', 'delimiter', '\n','whitespace', '');
    case 3
        storysource
        ctxfile = fopen(storysource,'r','n','UTF-8');
        filecontent = textscan(ctxfile,'%s', 'delimiter', '\n','whitespace', '');
        fclose(ctxfile);
end
text_lines=filecontent{1};
[lnes,~]=size(text_lines);
for ii=1:lnes
    disp(text_lines{ii}); 
end