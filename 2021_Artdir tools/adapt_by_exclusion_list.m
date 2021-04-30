function pic_list_out=adapt_by_exclusion_list(pic_list,ImageSourcePath)

if strcmp(ImageSourcePath,'C:\Users\jkerssemakers\Dropbox\JK_Art_archive\Art_Objects 2020 and before\')
exclude_dir_list=[
    {'2013_08_29 TimeLapseMovies\2013_DuinpanNW_raw'};...
    {'2013_08_29 TimeLapseMovies\2013timelapse_berlagebrug'};...
    {'2013_08_29 TimeLapseMovies\2013timelapse_duinpan'};...
    {'2018_10_19 Klei\rawpics'};...
    {'2014_03_23 Plein Kano\2014.04.03_10.41.06'};...
    {'2014_03_23 Plein Kano\2014.04.03_17.06.31'};...
    {'2014_03_23 Plein Kano\2014.04.03_17.14.15'};...
    {'2014_03_23 Plein Kano\2014.04.04_12.50.49 Nieuwe Vaart'};...
    {'2014_03_23 Plein Kano\MovieIms'};...
    {'2017_07_20 Rariteitenkabinet\Rariteiten'};...
    {'2006_09_12 VPRO\VPRO_sel1'}];
end
LX=length(exclude_dir_list);


[~,FF]=size(pic_list);
cnt=0;
for ii=1:FF
    fullpath=pic_list(ii).dirname;
    try_it=zeros(LX,1);
    for jj=1:LX
        try_it(jj)=1.0*contains(fullpath, char(exclude_dir_list(jj)));
    end
    exclude_it=sum(try_it);
    if exclude_it<1
        cnt=cnt+1;
         pic_list_out(cnt).dirname=fullpath;
         pic_list_out(cnt).filname=pic_list(ii).filname;
    end
end