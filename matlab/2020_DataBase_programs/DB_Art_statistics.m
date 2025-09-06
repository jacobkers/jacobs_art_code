function DB_Art_statistics
%Stub to do some art statistics

close all; clc; clear all
project_path=swap_path('Dropbox\JK_Art_recent\Continuous\2038_ArtDataBaseWebsite\\');
save_path=swap_path('Dropbox\JK_Art_recent\Continuous\2038_ArtDataBaseWebsite\\Database_Statistics\');
sourcefile='Jacob KerssemakersArtDatabase.xlsx';

formatOut = 'mmmm dd yyyy';
dt=datestr(now,formatOut);  

actions.get_production=1;
actions.get_residencetime=1;
actions.get_salestatistics=1;
actions.stocknumbers=1;
actions.stockvalue =1;

[catnumbers,catstrings]=xlsread(strcat(project_path,sourcefile));
[Headers, colno,entries]=fetch_entries(catnumbers,catstrings);

 %% production
 if actions.get_production;
     hx=1980:2025;
     labels=unique(entries.Type);
     excludelabels=[{'Theme'}, 
                    {'representation'}, 
                    {'photo'}];
     legenda=[]; counter=0;
     %1) per type
     for ii=1:length(labels);
        thistype=labels{ii};
        if ~ismember(thistype,excludelabels);
        counter=counter+1;
        Type_idx=find(strcmp(entries.Type,thistype));

        years=entries.When(Type_idx);

        entryhist(:,counter)=hist(years,hx);
        amount(counter)=length(Type_idx);
        legenda=[legenda, ...
                {Replace_underscores([thistype ['-N=',num2str(length(Type_idx))]])}];
        end
     end
     [~,sortit]=sort(amount,'descend');
     entryhist=entryhist(:,sortit);
     legenda=legenda(sortit);

     %2 All
     Type_idx=1:length(entries.Type);  %all
     years=entries.When(Type_idx);

     
     all_hist=hist(years,hx);
     
     hx'
     all_hist'
     
     figure(1);
     bar(hx(2:end),entryhist(2:end,:),'stacked');  hold on;
     plot(hx(2:end),all_hist(2:end),'r-');
     title('production');
     xlabel('jaar');
     ylabel('aantal');
     legend([legenda 'all'], 'Location', 'EastOutside');
     plotname=['b_produktie_per_', dt];
     saveas(gcf, [save_path plotname, '.jpg'], 'jpg'); 
 end
 
 
 
 
 
 %% Sale chance
 if actions.get_salestatistics
     labels=unique(entries.Type);
     includelabels=[   
    {'assembly'          },
    {'painting small/med'},
    {'palette knife'     },
    {'panorama'          }];

     excludelabels=[{'Theme'}, 
                    {'representation'}, 
                    {'photo'}, 
                    {'quicknotes'}, 
                    {'science_thesis'}];
     legenda=[]; counter=0;
     %1) general 
     idx_sold=find(strcmp(entries.Sold,'y')); LS=length(idx_sold);
     idx_unsold=find(strcmp(entries.Sold,'n')); LU=length(idx_unsold);
     Avsalechance=100*LS/(LS+LU);
     
     
     %2) per type
     %salepercentage=NaN*zeros(length(labels),length(labels));
     label_ii=0; sales=0; made=0;
     for ii=1:length(labels);
        thistype=labels{ii};
        %if ~ismember(thistype,excludelabels)
        if ismember(thistype,includelabels)
            label_ii=label_ii+1;
             
        Type_idx=find(strcmp(entries.Type,thistype));
        Type_idx_sold=find(strcmp(entries.Type,thistype)&strcmp(entries.Sold,'y'));
        Type_idx_unsold=find(strcmp(entries.Type,thistype)&strcmp(entries.Sold,'n'));
        
        made=made+length(Type_idx);
        sales=sales+length(Type_idx_sold);
        
        perc=100*length(Type_idx_sold)/(length(Type_idx));
        salepercentage(label_ii,label_ii)=perc;
        salesort(label_ii)=perc;
        dum=1;
        legenda=[legenda, ...
                {Replace_underscores([thistype ...
                ['-sold:',num2str(length(Type_idx_sold))], '-of-'...
                          num2str(length(Type_idx))])}];
        end
     end
     Avsalechance=sales/made*100;
     
      [~,sortit]=sort(salesort,'descend');
     salepercentage=salepercentage(sortit,sortit);
     legenda=legenda(sortit);
     figure(2);
     subplot(1,2,1)
     bar((1:label_ii),salepercentage, 'stacked'); hold on;
     plot((1:label_ii),(1:label_ii)*0+Avsalechance, 'r-')
     ylabel('verkoopkans');
     title('verkoopkans');
     %legend([legenda ,{'gemiddeld'}]);
     legend([legenda, {'gemiddeld'}], 'Location', 'NorthOutside');
     plotname=['a_verkoopkans_per_', dt];
     saveas(gcf, [save_path plotname, '.jpg'], 'jpg');
 end
 
 if actions.get_residencetime
     Hometime=entries.WhenSold-entries.When;
     sel=find((Hometime>=0)&strcmp(entries.Sold,'y'));
     Hometime=Hometime(sel);
     yrs=1:10;
     HistSales=hist(Hometime, yrs);
     if 1
         figure(2)
         subplot(1,2,2);
         bar(yrs,HistSales/sum(HistSales)*100); hold on;
         title('doorloop');
            ylabel('percentage van verkopen');
            xlabel('jaren op voorraad');
         plotname=['a_verkoopkans_per_', dt];
         saveas(gcf, [save_path plotname, '.jpg'], 'jpg');
     end
     figure(3);
     subplot(2,1,1);
     bar(yrs,HistSales/sum(HistSales)*100); hold on;
     title('doorloop');
    ylabel('percentage van verkopen');
    xlabel('jaren op voorraad');
    subplot(2,1,2);
     plot(yrs,cumsum(HistSales/sum(HistSales)*100), 'ro-');
    ylabel('percentage van verkopen');
    xlabel('jaren op voorraad');
    plotname=['b_doorlooptijd_', dt];
    saveas(gcf, [save_path plotname, '.jpg'], 'jpg');
     dum=1;
 end

 if actions.stockvalue 
    saleschance=0.1;    
   [allworks_value,value_works]=get_art_value(entries,saleschance);
   value_works(isnan(value_works))=0;
   value_works=round(1.09*value_works);  %BTW
   hdrs=[{'filename'} {'price'}];
   xlswrite('prijzen_inc.xlsx',hdrs,'Sheet1','A1');
   xlswrite('prijzen_inc.xlsx',entries.FileNames,'Sheet1','A2');
   xlswrite('prijzen_inc.xlsx',value_works,'Sheet1','B2');
 end 
    
 
    %Stocks 
    if actions.stocknumbers
     Statustypes= unique(entries.Status); 
     LS=length(Statustypes);
     clr=repmat([{'k'},{'b'},{'r'},{'m'},{'g'}],1,5);
     amount=[];
     for ii=1:LS;
        thisstatus=Statustypes{ii};       
        status_idx=find(strcmp(entries.Status,thisstatus));
        amount(ii)=length(status_idx);
     end
     [amount,sortit]=sort(amount,'descend');
     legenda=Statustypes(sortit);
      for ii=1:LS;
        bar(ii,amount(ii),clr{ii}); hold on;
      end
     dt = datestr(now, 'mmmm_dd_yyyy');
     title(Replace_underscores(['Voorraad-' dt]));
     legend(legenda);
     dum=1;   
    end
 
    
     function [allworks_value,value_works]=get_art_value(entries,saleschance);
  %% value
  %field 'status' : written off=0, out, stock or ready-for sale
     %rules
    %      basic pricing is %
    %      50 minimum
    %      150 for small painting   (L+H 0.7; L*H = 0.12)
    %      800 for panorama         (L+H 2.3, L*H ~0.6 m2)
    %      1500 for 'assembly'      (L+H 2,   L*H ~1 m2) 
    
    %ready-for-sale price factors:  
    %       -(L+H)*3+50
    %       -less than 5 years old, otherwise written off
    %       -specific type factors: 'assembly' is lots of stitching
            %'stock' implies 
            %putting on wood (10,- per m circumference),  
            %one hr work, extra  100,-: subtract from stock value minimum zero 
    %special factors
    %       -paperwork needs framing, glueing etc and sells very rarely: set at
    %       -zero as long as in stock
    %       -sculpture same 
    %not for sale: quicknotes, studies, poor quality, favorites
    %----------------------------------------------------------------
    %1) stock status
     isnotwrittenoff=(~strcmp(entries.Status,'written off'));
     isdrawing=(strcmp(entries.Technique,'colno.Drawing')|...
                  strcmp(entries.Technique,'B/W Drawing'));
     ispainting=(strcmp(entries.Technique,'Oil/Acrylic'));
     isavailable=(strcmp(entries.Status,'stock')|strcmp(entries.Status,'ready for sale'));  
     
     isstock=(strcmp(entries.Status,'stock'));
     isassembly=(entries.Lanes>1);    
     
     aspect_ratio=max([entries.Length./entries.Height entries.Height./entries.Length]')';
     area_value_ori=((entries.Length+entries.Height).*(3+3.*isassembly))+((aspect_ratio-1)*20);  %assemblies
      
     stock_preparecosts=150*(isstock&ispainting);
        
     value_works=isavailable.*(~(isdrawing.*isstock)).*area_value_ori...
                                     -stock_preparecosts;
     value_works(value_works<0)=0;     
     
     allworks_value=saleschance*nansum(value_works)    
     dum=1;

 