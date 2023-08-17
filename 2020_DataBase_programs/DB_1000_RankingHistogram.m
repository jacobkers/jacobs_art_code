function RankingHistogram

inpth='C:\Users\jkerssemakers\Dropbox\JK_Art_recent\Continuous\2038_ArtDataBaseWebsite\';
infile='YearRank.txt';
Rankings=dlmread(strcat(inpth,infile));
ranked=find((Rankings(:,2)>0)&(Rankings(:,1)>0));
Rankings=Rankings(ranked,:);
N=length(Rankings);
Yrs=(Rankings(:,1));
Rnks=(Rankings(:,2));
GradeAx=0:1:10;
HistRankings=hist(Rnks,GradeAx);
HistRankingsPerc=HistRankings/length(Rnks)*100;
close all;
subplot(2,2,1);
bar(GradeAx,HistRankingsPerc)
ylabel('% of Rankings');
xlabel('Ranking');
subplot(2,2,3);
bar(GradeAx,N-cumsum((HistRankings)))
ylabel('left out');
xlabel('Ranking');
subplot(2,2,2);
Scatax=randn(length(Yrs),1);
plot(Yrs+Scatax,Rnks,'o');
ylabel('Ranking');
xlabel('Year Made');


