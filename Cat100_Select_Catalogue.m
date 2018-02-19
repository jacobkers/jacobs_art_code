  function [numdat,textdat,datedat]=Select_data(ExpoSource);
   nme=strcat(ExpoSource(1).dirname,'\',ExpoSource(1).filname);
  [numdat,textdat]= xlsread(nme);
   datedat=datenum('30-Dec-1899') + numdat;    
   %commands that work
    % datenum('12-june-12')
    %datestr(datedat(4,1),2)