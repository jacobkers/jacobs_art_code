function analyze_google_maps_listing
%Read a large text file (as pasted from word) to find descriptions of jpg art
%allows easy editing in word

%Jacob Kers, 2022
cur_code_pth=pwd; cd .. ; main_code_path=pwd; addpath([main_code_path '\tools']);
cd(cur_code_pth);
textpath=[cur_code_pth, '\google_texts\'];
outpath=[cur_code_pth, '\results\'];
keyword='kunstuitleen_regio_';
cd(textpath);
filenames=dir(['*', keyword,'*']);
LF=length(filenames);
cd(cur_code_pth);
places=[];
reviews=[];
adress=[];
region=[];
for ii=1:LF
    nm=filenames(ii).name;
    kw1=strfind(nm, "regio_");
    regio=nm(kw1+6:end-4);
    filecontent=textread([textpath,nm], '%s', 'delimiter', '\n','whitespace', ''); 
    filecontent=clean_content(filecontent);
    Artplace=Evaluate_googlemaps_file(filecontent);  
    %% loop 2 to transfer new titles to excel 
    for ii=1:length(Artplace.name_of_place)
        places=[places ; {char(Artplace.name_of_place{ii})}]; 
        reviews=[reviews ; {char(Artplace.reviews{ii})}];
        adress=[adress ; {char(Artplace.location{ii})}]; 
        region=[region ; {char(regio)}];
    end
end
[places,idx]=unique(places);
reviews=reviews(idx);
adress=adress(idx);


target_excel=[outpath,[keyword, '_results_temp.xlsx']]
columnnames=[{'places'}, {'reviews'}, {'adress'}, {'regio'}];
%excel   format
xlswrite(target_excel,columnnames,'Sheet1','A1');
xlswrite(target_excel,places,'Sheet1','A2');
xlswrite(target_excel,reviews,'Sheet1','B2');
xlswrite(target_excel,adress,'Sheet1','C2');
xlswrite(target_excel,region,'Sheet1','D2');

    function Artplace=Evaluate_googlemaps_file(content)
    %This function evaluates a piece of google maps text 
%     [rule] example:------------------------------------ 
%     [start]:end of space
%     [drop]: "Mooie kunstuitleen keuze uit meer dan 4000 kunstwerken" 
%     [1.title] STUDIO JAAP REEDIJK Atelier Galerie Kunstuitleen  
%     [2.reviews] 5.0(1)
%     [3a/b. label_and_location] Art gallery · Oostdijk 63 : RULE: adress starts after " · "
%     [drop] Closed ⋅ Opens 10 am Wed
        lc=length(content);  
        cnt=0;
        for kk=2:lc-3  %read in all lines to find line indices of captions
            try_lne_min1=(char(content(kk-1)));  %this is the last line
            try_lne_1=(char(content(kk)));  %this is the current line
            try_lne_2=(char(content(kk+1)));  
            try_lne_3=(char(content(kk+2))); 
            paragraph_start=isempty(try_lne_min1)&(~isempty(try_lne_1))&(~contains(try_lne_1, '"'));
            %various text to recognize comments           
            if paragraph_start %found a caption!
                cnt=cnt+1;
                Artplace.name_of_place{cnt}=char(try_lne_1);
                Artplace.reviews{cnt}=char(try_lne_2);
                type_location=char(try_lne_3);
                has_loc=strfind(type_location, " · ");
                if ~isempty(has_loc)
                    Artplace.location{cnt}=type_location(has_loc+3:end);
                else
                    Artplace.location{cnt}=char("no location");
                end               
            end  
        end


