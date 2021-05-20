function Enhance_it_usingDB(outim,xc,yc,hh,ww,enhanceoption,thisentry);  %enhanceim=

if nargin <6
    close all;
    pth='C:\Users\jkerssemakers\Dropbox\JK_Art_recent\2021_ArtDataBaseWebsite';
    nme='\DataBase_Works\2015_04_02 Fietsenkettingen.jpg';  %BW in color
    
    nme='\DataBase_Works\2007_2008_00 Wackers1_VanAmstel_Lokatie_073.jpg';  %yellow drawing
    
    ww=1000;
    hh=500;
    loadim=double(imread(strcat(pth,nme))+1);
    %outim=double(Scale_it(loadim,100,100));
    outim=loadim;
    xc=500  ;
    yc=250;
    enhanceoption='MaxContrast';
    
   Headers=catstrings(1,:);
 colno.index=find(strcmp(Headers,'index')); %identify type column
 colno.type=find(strcmp(Headers,'main/other')); %identify type column 
 colno.subj=find(strcmp(Headers,'subject')); %identify type column 
 colno.place=find(strcmp(Headers,'place')); %identify type column
 colno.technique=find(strcmp(Headers,'technique')); %identify type column
 colno.filename=find(strcmp(Headers,'filename')); %identify type column
 colno.ranked=find(strcmp(Headers,'ranking')); %identify type column
 colno.sold=find(strcmp(Headers,'sold')); %identify type column
 colno.owner=find(strcmp(Headers,'owner')); %identify type column
 colno.show=find(strcmp(Headers,'show')); %identify type column
 colno.where=find(strcmp(Headers,'where')); %identify type column
 colno.lanes=find(strcmp(Headers,'lanes')); %identify type column
 colno.price=find(strcmp(Headers,'price')); %identify type column
 colno.aspectratio=find(strcmp(Headers,'aspectratio')); %identify type column
 colno.year=find(strcmp(Headers,'year')); %identify type column
 colno.year_sold=find(strcmp(Headers,'year out')); %identify type column
 colno.status=find(strcmp(Headers,'status')); %identify type column
 colno.length=find(strcmp(Headers,'length')); %identify type column
 colno.height=find(strcmp(Headers,'height')); %identify type column
 
%Define some columns for selection
 entries.FileIndex=catnumbers(1:end,colno.index);
 entries.Subject=catstrings(2:end,colno.subj);
 entries.Type=catstrings(2:end,colno.type);
 entries.Place=catstrings(2:end,colno.place);
 entries.Technique=catstrings(2:end,colno.technique);
 entries.Material

end

%get bulk histogram
%get edge histogram

%check format
%load_format(DB_info)
%likely_BW
%likely_Whitedges
%likely_too_dark

hh=round(hh);
ww=round(ww);
[~,~,dd]=size(outim);

%build weight factor
mw=round(ww/2); mh=round(hh/2);
[XX,YY]=meshgrid(-mw:mw,-mh:mh);
flatwgt=ones(hh,ww);
RaRa=(XX.^2+YY.^2).^0.5;
wgt=exp(-(RaRa/(0.5*mw)).^2);

localwgt=wgt(ceil(yc),ceil(xc));

ColorRanges=Get_ranges((outim));

colormin=min(ColorRanges(:,1)); %min of red/green/blue
colormax=max(ColorRanges(:,3)); %max of red/green/blue


enhanceim=0*outim;
switch enhanceoption
    case 'AsIs'
        enhanceim=outim;
    case 'BrightEdges'; 
        for jj=1:dd , 
            enhanceim(:,:,jj)=255*(1-localwgt)+255*localwgt*(outim(:,:,jj)-colormin)/(colormax-colormin); 
        end  
    case 'MaxContrast'; 
        for jj=1:dd , 
            enhanceim(:,:,jj)=0+255*(outim(:,:,jj)-colormin)/(colormax-colormin); 
        end    
    case 'DarkEdges'; 
        for jj=1:dd , 
            enhanceim(:,:,jj)=200*(localwgt-0.5)+300*(outim(:,:,jj)-colormin)/(colormax-colormin); 
        end    
end

outim = uint8(round(outim - 1)); 
enhanceim = uint8(round(enhanceim - 1)); 

if nargin < 5
    figure(1); pcolor(wgt); shading flat
    figure(2); subplot(1,2,1); imshow(outim); shading flat;
    figure(2); subplot(1,2,2); imshow(enhanceim); shading flat
end;

function ColorRanges=Get_ranges(outim);
[~,~,dd]=size(outim);
ColorRanges=zeros(dd,4);
for jj=1:dd
    CC=(outim(:,:,jj)+1);
    ColorRanges(jj,:)=[min(CC(:)) median(CC(:)) max(CC(:)) 4*std(CC(:))];
    %lo med hi 95%
end
