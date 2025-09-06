function analyze_google_maps_listing
%Read a large text file (as pasted from word) to find descriptions of jpg art
%allows easy editing in word

%Jacob Kers, 2022
cur_code_pth=pwd; cd .. ; main_code_path=pwd; addpath([main_code_path '\tools']);
cd(cur_code_pth);

textpath=[cur_code_pth, '\google_texts\'];
inpath=swap_path('Dropbox\JK_Art_recent\Continuous\Art_Admin\')
outpath=[cur_code_pth, '\results\'];
keyword='kunstuitleen_regio';
keyword='galerie_of_kunstuitleen_regio';

%compare with existing file
source_excel=[inpath,'contactlijst_BASIS_met_status.xlsx'];
[numdat,textdat]=xlsread(source_excel);
Headers=textdat(1,:);

%Bron	index	places	adress	plaats	regio	50x50_center	rating	reviews	checked?	bekenden/gerelateerd	werk daar?
existing_places=textdat(2:end,(strcmp(Headers,'places')));

N_so_far=length(existing_places);

LKW=length(keyword);
cd(textpath);
filenames=dir(['*', keyword,'*']);
LF=length(filenames);
cd(cur_code_pth);

google_places=[];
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
                %Bron	index	places	adress	plaats	regio	50x50_center	rating	reviews	checked?	bekenden/gerelateerd	werk daar?
                thisplace=Artplace.name_of_place{jj};
                already_exists=find(strcmp(thisplace,existing_places)==1);
                    if isempty(already_exists) 
                        new_row=[{keyword}, ...
                                 {1000}, ...
                                 {char(Artplace.name_of_place{jj})}, ...
                                 {char(Artplace.location{jj})}, ...
                                 {'dummy_plaats'}, ...
                                 {char(region)}, ...
                                 {char(center)}, ...    
                                 {char(Artplace.rating{jj})}, ...
                                 {char(Artplace.reviews{jj})}, ...
                                 {'x'}, ...
                                 {'x'}, ...
                                 {'x'}, ...
                                 {'x'}, ...
                                 {'x'}, ...
                                 {'x'}];

                    google_places=[google_places ; new_row];
                end
        end
    end
end
if ~isempty(google_places)    
    %remove double entries:
    google_place_list=google_places(:,3);
    [newlist,idx]=unique(google_place_list);
    new_places=google_places(idx,:);
    disp(['found:', num2str(length(newlist))]);
    %save
    formatOut = 'mmmm dd yyyy HH_MM_SS_AM';
    target_excel=[outpath,[keyword, '_results_NEW_',datestr(now,formatOut),'.xlsx']];
    %excel   format
    xlswrite(target_excel,Headers,'Sheet1','A1');
    xlswrite(target_excel,new_places,'Sheet1','A2');
else
    disp(['found:', num2str(0)]);
end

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


