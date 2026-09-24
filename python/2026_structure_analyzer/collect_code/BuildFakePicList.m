function [picstoplace,improps]=BuildFakePicList;
 %build an artificial picture list
 %format: idxes' widths' heights' RR' GG' BB' aspectratios' selector'
 %[idx filcode_a filcode_b #lanes width height Av_red Av_gre Av_blu aspectratios selector ]'
    Npic=200;
    idxes=1:Npic;
    maxXpicsize=500; %cm
    minXpicsize=10;
    maxYpicsize=50;
    minYpicsize=10;
    selector=zeros(1,Npic);
    filcode_a=1:Npic;
    filcode_b=1:Npic;
    names=num2cell(filcode_a);
    
    
    if 1
    widths=floor(minXpicsize+(maxXpicsize-minXpicsize)*(rand(1,Npic)));
    heights=floor(minYpicsize+(maxYpicsize-minYpicsize)*(rand(1,Npic)));
    fm=0.1;  %multilane fraction
    mxlane=2;
    lanes=round(1+mxlane*(0.5-(1-fm)+(rand(1,Npic))));
    else
    widths=ones(1,Npic)*200;
    heights=ones(1,Npic)*20;
    lanes=ones(1,Npic);
    end
    
    aspectratios=widths./heights;
    RR=1+ceil(250*(rand(1,Npic)));
    GG=1+ceil(250*(rand(1,Npic)));
    BB=1+ceil(250*(rand(1,Npic)));

    
    picstoplace=[idxes' filcode_a' filcode_b', lanes' widths' heights' RR' GG' BB' aspectratios' selector'];
    
    improps.names=names;
    improps.lanes=lanes';
    improps.widths=widths';
    improps.heights=heights';
    improps.aspectratios=aspectratios;
    improps.Red=RR';
    improps.Green=GG';
    improps.Blue=BB'
    improps.Hue=(BB+GG+RR)/3;
   