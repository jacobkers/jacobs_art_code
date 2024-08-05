function analyze_google_maps_listing
%Read a large text file (as pasted from word) to find descriptions of jpg art
%allows easy editing in word

%Jacob Kers, 2022
cur_code_pth=pwd; cd .. ; main_code_path=pwd; addpath([main_code_path '\tools']);
cd(cur_code_pth);

textpath=[cur_code_pth, '\google_texts\'];
outpath=[cur_code_pth, '\results\'];
keyword='kunstuitleen_regio';
keyword='galerie_of_kunstuitleen_regio';

%compare with existing file
source_excel=[outpath,[keyword, '_results_BASIS.xlsx']]
[numdat,textdat]=xlsread(source_excel);
Headers=textdat(1,:);

existing_index=numdat(1:end,(strcmp(Headers,'index')));
existing_places=textdat(2:end,(strcmp(Headers,'places')));
existing_rating=numdat(1:end,(strcmp(Headers,'rating')));
existing_reviews=numdat(1:end,(strcmp(Headers,'reviews')));
existing_adress=textdat(2:end,(strcmp(Headers,'adress')));
existing_regions=textdat(2:end,(strcmp(Headers,'regio')));
existing_centers=textdat(2:end,(strcmp(Headers,'50x50_center')));	
existing_checked=textdat(2:end,(strcmp(Headers,'checked?')));
existing_relatie=textdat(2:end,(strcmp(Headers,'bekenden/gerelateerd')));
	
N_so_far=max(existing_index);

LKW=length(keyword);
cd(textpath);
filenames=dir(['*', keyword,'*']);
LF=length(filenames);
cd(cur_code_pth);
places=[];
rating=[];
reviews=[];
adress=[];
centers=[];
regions=[];
for ii=1:LF
    nm=filenames(ii).name;
    kw1=strfind(nm, "regio_");
    region=nm(1:2);
    center=nm(kw1+6:end-4);
    filecontent=textread([textpath,nm], '%s', 'delimiter', '\n','whitespace', ''); 
    filecontent=clean_content(filecontent);
    Artplace=Evaluate_googlemaps_file(filecontent);  
    %% loop 2 to transfer new titles to excel
    if ~isempty(Artplace.okay_art)
        for jj=1:length(Artplace.name_of_place)
                places=[places ; {char(Artplace.name_of_place{jj})}];
                rating=[rating ; {char(Artplace.rating{jj})}];
                reviews=[reviews ; {char(Artplace.reviews{jj})}];
                adress=[adress ; {char(Artplace.location{jj})}]; 
                regions=[regions ; {char(region)}];
                centers=[centers ; {char(center)}];
        end
    end
end

%remove double entries:
if 1
    [places,idx]=unique(places);
    rating=rating(idx);
    reviews=reviews(idx);
    adress=adress(idx);
    regions=regions(idx);
    centers=centers(idx);
end

if 1
    %remove existing entries:
    new_places=[];
    idx=[];
    dummy_text=[];
    for ii=1:length(places)
        thisplace=places(ii);
        already_exists=find(strcmp(thisplace,existing_places)==1);
        if isempty(already_exists)
            idx=[idx;  ii];
            dummy_text=[dummy_text; {'dummy'}];
        end
    end
    dummy_num=[dummy_text; {'dummy'}];
    new_places=places(idx);
    new_rating_txt=rating(idx);
    new_reviews_txt=reviews(idx);
    new_adress=adress(idx);
    new_regions=regions(idx);
    new_centers=centers(idx);
end

%transform:
for jj=1:length(new_rating_txt)
    new_rating(jj,1)=str2double(new_rating_txt{jj});
    new_reviews(jj,1)=str2double(new_reviews_txt{jj});
    new_index(jj,1)=N_so_far+jj;
end
all_index=[existing_index ; new_index];
all_places=[existing_places ; new_places];
all_adress=[existing_adress; new_adress];
all_regions=[existing_regions; new_regions];
all_centers=[existing_centers; new_centers];
all_rating=[existing_rating; new_rating];
all_reviews=[existing_reviews; new_reviews];
all_checked=[existing_checked; dummy_text];
all_relatie=[existing_relatie; dummy_text];


formatOut = 'mmmm dd yyyy HH_MM_SS_AM';
target_excel=[outpath,[keyword, '_results_temp_',datestr(now,formatOut),'.xlsx']]
columnnames=[{'places'},  {'adress'}, {'regio'},{'50x50_center'},{'rating'}, {'reviews'},];
%excel   format
xlswrite(target_excel,Headers,'Sheet1','A1');
xlswrite(target_excel,all_index,'Sheet1','A2');
xlswrite(target_excel,all_places,'Sheet1','B2');
xlswrite(target_excel,all_adress,'Sheet1','C2');
xlswrite(target_excel,all_regions,'Sheet1','D2');
xlswrite(target_excel,all_centers,'Sheet1','E2');
xlswrite(target_excel,all_rating,'Sheet1','F2');
xlswrite(target_excel,all_reviews,'Sheet1','G2');
xlswrite(target_excel,all_checked,'Sheet1','H2');
xlswrite(target_excel,all_relatie,'Sheet1','I2');


    function Artplace=Evaluate_googlemaps_file(content)
    %This function evaluates a piece of google maps text 
%     [rule] example:------------------------------------ 
%     [start]:end of space
%     [drop]: "Mooie kunstuitleen keuze uit meer dan 4000 kunstwerken" 
%     [1.title] STUDIO JAAP REEDIJK Atelier Galerie Kunstuitleen  
%     [2.reviews] 5.0(1)
%     [3a/b. label_and_location] Art gallery · Oostdijk 63 : RULE: adress starts after " · "
%     [drop] Closed ⋅ Opens 10 am Wed
        Artplace=struct('okay_art', []);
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
                
                %metrics
                reviews=char(try_lne_2);
                has_review=strfind(reviews, "(");
                fishy_metrics=0;
                if ~ isempty(has_review)
                    nr_start=has_review+1;
                    nr_stop=strfind(reviews, ")")-1;
                    rating_str=char(reviews(1:nr_start-2));
                    reviews_str=char(reviews(nr_start:nr_stop));
                    reviews_num=str2num(reviews_str);
                    single_artist=strcmp(rating_str,'5.0') && strcmp(reviews_str,'1');
                    geen_reuring=reviews_num<5;
                    if single_artist | geen_reuring                          
                        fishy_metrics=1;
                    end
                else
                    rating_str=char('no review');
                    reviews_str=char('-1');
                    fishy_metrics=1;
                end
                %location:
                type_location=char(try_lne_3);
                has_loc=strfind(type_location, "�");
                if ~isempty(has_loc)
                    location=type_location(has_loc+1:end);
                else
                    location=char("no location");
                end
                okay_art=has_loc&(~fishy_metrics);
                if okay_art
                    cnt=cnt+1;
                    Artplace.okay_art{cnt}=1;
                    Artplace.name_of_place{cnt}=char(try_lne_1);
                    Artplace.location{cnt}=location;
                    Artplace.rating{cnt}= rating_str;
                    Artplace.reviews{cnt}= reviews_str;
                end          
            end  
        end


