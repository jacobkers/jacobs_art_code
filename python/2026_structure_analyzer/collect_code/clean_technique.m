function tech=clean_technique(DB_technique);
       %replace by sharter names
       tech='';
       switch DB_technique
           case '3D', tech='3D';
           case 'Acrylic', tech='OAV';
           case 'Col', tech='KLT';
           case 'Col.', tech='KLT';
           case 'Col.Drawing', tech='KLT';
           case 'B/W Drawing', tech='ZWT';
           case 'Collage', tech='VAR';
           case 'Sculpture', tech='3D';
           case 'Oil/Acrylic', tech='OAV';
           case 'Digital', tech='DIG';
           case 'Screen Print Series', tech='ZFD';
           case 'Wood', tech='3D';
       end