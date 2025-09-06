function Places_text=Build_places_text(DB_props,placed)
    placelist0=unique(DB_props.Place(placed));
    sel=find(~strcmp(placelist0, 'No_field'));
    placelist0=placelist0(sel);
    Places_text=[];
    LP=length(placelist0);
    for ii=1:LP
        thisplace=char(placelist0{ii});
        if ~isempty(thisplace)
            if isempty(Places_text)
                Places_text=thisplace;
            else
                Places_text= [Places_text, '; ', thisplace];
            end
        end
    end