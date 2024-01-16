%Art Miner
%This stub reads my art from a single directory and analyzes it
%Jacob 2014
close all;
initval.inpath='D:\jkerssemakers\My Documents\0JK_Art_Recent\2014_Art_All';

cd(initval.inpath); 

FileProps=dir('*.jpg');

lf=length(FileProps)
c=0;
yrs=[];
for j=1:lf
FileName=FileProps(j).name ;
yr=str2num(FileName(1:4));
    if ~isempty(yr)
        c=c+1;
        yrs(c,:)=[yr c];
    end
end
plot(yrs(:,1), yrs(:,2),...
    'LineWidth',3);
title('Jacobs Drawings & Painting Production');
xlabel('Year');
ylabel('Total Count');
axis([1980 2015 0 4200]);