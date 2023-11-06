function DB_1000_RankingHistogram
%reads the ranking column
InPath='D:\jkerssemakers\Dropbox\JK_Art_recent\Continuous\2038_ArtDataBaseWebsite\';
OutPath=swap_path('\Dropbox\JK_Art_recent\Continuous\matlab_art_output\2021_Ranking\');
sourcefile='Jacob KerssemakersArtDatabase.xlsx';  %source database
[numdat,txtdat]=xlsread(strcat(InPath,sourcefile));
%the 'numdat' rows are shifted one, column indexes are identical
%for re-writing, use first numdat row to detrmine text or numeric input
%(for text, numeric is empty)
Headers=txtdat(1,:); 
rank_col=find(strcmp(Headers,'ranking')); %identify type column
Rankings=numdat(1:end,rank_col);

sel=find(Rankings>0);
N=length(sel);
grade_spreader=0.05*randn(N,1);  %spread it

AdaptedRankings=Rankings;
AdaptedRankings(sel)=AdaptedRankings(sel)+grade_spreader;

GradeAx=0:0.1:10;
HistRankings1=hist(Rankings,GradeAx);
HistRankings2=hist(AdaptedRankings,GradeAx);
close all;
bar(GradeAx,HistRankings2, 'b'); hold on;
bar(GradeAx,HistRankings1, 'r'); hold on;
ylabel('% of Rankings');
xlabel('Ranking');

xlswrite([OutPath, 'DB1000_RankingHistogram_output.xlsx'], AdaptedRankings, 'Sheet1', 'A1');




