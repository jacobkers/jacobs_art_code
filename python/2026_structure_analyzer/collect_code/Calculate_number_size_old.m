function [hh_tot,cc_tot,hh_n,cc_n]=Calculate_number_size(hh,cc,no,stripunits,initval);
    %calculate the augmented image size
    Lno=ceil(log10(no+0.01));
    h0=90;
    w0=60;
    %pre_calculate final number size
    %number size ori
    preH0=h0;
    preW0=Lno*w0;
    %added top and bottom white; one strip    
    preH1=((initval.numberfraction)*preH0+ceil(preH0/10));
    preW1=preW0;
    %added multi-strips
    preH2=stripunits*preH1;
    preW2=preW1;    
    %adapt to art picture; simulate scaling
    scalit=max([preH2/hh preW2/cc]');
    hh_n=round(preH2/scalit);
    cc_n=round(preW2/scalit);
    hh_tot=hh_n;
    cc_tot=cc_n+cc;
    dum=1;