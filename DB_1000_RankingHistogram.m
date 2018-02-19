function RankingHistogram

inpth='D:\jkerssemakers\My Documents\JK Art Recent\2016_11_16 WebsiteStuff\';
infile='YearRank.txt';
Rankings=dlmread(strcat(inpth,infile));
ranked=find((Rankings(:,2)>0)&(Rankings(:,1)>0));
Rankings=Rankings(ranked,:);

Yrs=(Rankings(:,1));
Rnks=(Rankings(:,2));
GradeAx=0:5:100;
HistRankings=hist(Rnks,GradeAx)/length(Rnks)*100;
close all;
subplot(1,2,1);
bar(GradeAx,HistRankings)
ylabel('% of Rankings');
xlabel('Ranking');
subplot(1,2,2);
Scatax=randn(length(Yrs),1);
plot(Yrs+Scatax,Rnks,'o');
ylabel('Ranking');
xlabel('Year Made');


