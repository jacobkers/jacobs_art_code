function outcontent=clean_content(content);
if nargin < 1
    content=[{'aaa aaa aaa    aaaaa aaaaaa'};
        {'  bbba     bbb aaa   bb aaaaaa'};
        {'aaa aaa    aaa    aaaaa aaaaaa'};
        {'aaa aaa aaa       aaaaa aaaaaa'}]
end
%reove multiple spaces
outcontent=content;
lc=length(content); 
for kk=1:lc
    subline=(char(content(kk)));
    blanks_idx=(strfind((subline),blanks(1)));
    %check which of these have a preceding spaces (to be sure)
    pre_try_idx=blanks_idx-1;
    pre_try_idx(pre_try_idx<1)=1;
    sel=strfind((subline(pre_try_idx)),blanks(1));
    multi_blanks_idx=blanks_idx(sel);
    LL=length(subline);
    goodchars=find(~ismember(1:LL,multi_blanks_idx));
    outcontent(kk,1)={subline(goodchars)};
end

dum=1;
