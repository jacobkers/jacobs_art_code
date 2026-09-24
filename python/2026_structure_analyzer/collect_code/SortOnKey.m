
function sorteer=SortOnKey(rij,key)
%this function reads a (index,props) array ands sorts along the index with one of the
%props as sort key; largestst first

if nargin<2 %Test_row
    rij=[[1,2,3,4]',[0,2,0,2]',[8,7,6,5]',[8,7,6,5]',[8,7,6,5]']
    key=2
end


size=length(rij(:,1));
sorteer=0*rij;
buf=rij;
for i=1:size
    [g,h]=max(buf(:,key));
    sorteer(i,:)=buf(h,:);
    buf(h,key)=min(buf(:,key))-1;  %out of search
end



