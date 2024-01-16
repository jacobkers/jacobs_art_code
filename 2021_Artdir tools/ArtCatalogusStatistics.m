%ArtStatistics
close all; 
reloadit=1;
if reloadit
 clear all
art.inpath='D:\jkerssemakers\My Documents\0JK_Art\';
art.catfile='Catalogus Art All.xlsx';
[numdat,textdat]=xlsread(strcat(art.inpath,art.catfile));
end

LL0=numdat(:,1);        %(horizontal) length of all paintings

unsel0=find(LL0~=0);    %unclassified (length 0)
LL=numdat(unsel0,1);    %(horizontal) length of classified paintings
li=length(LL);
WW=numdat(unsel0,2);    %width
soldstrings=textdat(unsel0+1,5);  %sales field

art.filed=length(LL0);
art.measured=length(unsel0)

sold=zeros(art.measured,1);
for ii=1:art.measured
sold(ii)= ~isempty(strfind(char(soldstrings{ii}), 'sold'));
end
art.sold=sum(sold)
sel=find(sold);
LLsold=LL(sel);

binax=0:50:1100;
LLhist=hist(LL,binax);
LLsoldhist=hist(LLsold,binax);
subplot(2,2,1);
bar(binax, LLhist); hold on;
bar(binax, LLsoldhist, 'r');
legend('made', 'sold');

subplot(2,2,2);
bar(binax, LLsoldhist./LLhist*100); hold on;
legend('chance');

art

