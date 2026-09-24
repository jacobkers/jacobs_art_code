function  scalebar=Make_scalebar(targetheight,stripunits,pix_per_cm,Lcm,units);
     %L,units in cm
     Lpix=round(Lcm*pix_per_cm);     
     Lpix_units=round(units*pix_per_cm);
     Wpix=round(max([1 ceil(targetheight/stripunits/20)]));
     Wpix_str=round(max([1 Lpix_units/100]));
     reps=ceil(Lcm/(2*units));  %scale bar
     yinyang=[zeros(Wpix,Lpix_units) zeros(Wpix,Lpix_units)+254];
     scalebar=repmat(yinyang,1,reps,1);
     [~,Ls,~]=size( scalebar);
     if 0      Lc=min([Ls Lpix]); else
               Lc=Ls; 
     end
     scalebar=[zeros(Wpix_str,Lc);scalebar(:,1:Lc,:);zeros(Wpix_str,Lc)];  
     scalebar(1:end,1,:)=0; 
     scalebar(1:end,end,:)=0;
     dum=1;