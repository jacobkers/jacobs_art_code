function tech=clean_technique(DB_technique);
       %replace
       tech='';
       switch DB_technique
           case '3D', tech='3D';
           case 'Acrylic', tech='Acryl';
           case 'Col', tech='Tekenwerk';
           case 'Col.', tech='Tekenwerk';
           case 'Col.Drawing', tech='Tekenwerk';
           case 'B/W Drawing', tech='Inkt';
           case 'Sculpture', tech='Sculptuur';
           case 'Oil/Acrylic', tech='Olie/Acryl';
           case 'Digital', tech='Digitaal';
           case 'Screen Print Series', tech='Zeefdruk';
           case 'Wood', tech='3D';
       end