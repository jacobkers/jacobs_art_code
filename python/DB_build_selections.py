
from pathlib import Path
import shutil
import pandas as pd


def DB0252_Just_Resave_WorkSelection(
        all_entries,
        image_source_path,
        image_out_path,
        selection=None,
        write_cat=True,
        scale_it=0,
        overwrite=False,
):
    """
    Select artworks from the art database, copy their JPG images
    to another directory, and write a compact catalogue text file.

    Parameters
    ----------
    all_entries : pandas.DataFrame
        Full art database, as returned by DB_read_art_db.

    image_source_path : str or Path
        Directory containing the original artwork JPG files.

    image_out_path : str or Path
        Destination directory.

    selection : pandas.Series or None
        Boolean selection mask. If None, selects Mains >= 1
        and Sold == 'n'.

    write_cat : bool
        Write catalogue.txt.

    scale_it : int
        Maximum image dimension (0 = no scaling).

    overwrite : bool
        Replace existing images.
    """

    image_source_path = Path(image_source_path)
    image_out_path = Path(image_out_path)

    # Matlab cases:
    # 1     Ranking > 2;
    # 2 Technique, 'B/W Drawing' & (all_entries.Ranking >= 3
    # 5 Type, 'panorama' & (strcmp(Technique, 'B/W Drawing'
    # 6 Type, 'science'
    # 7 Type, 'other' & (strcmp(Place, 'Academy/Course'
    # 8, Type, 'Panorama' & (strcmp(Technique, 'Oil/Acrylic'
    # 9 Sold, 'n' & ~strcmp(all_entries.Type, 'quicknotes'
    # 11, Type, 'portrait/model' & (Ranking == 0
    # 12 Type, 'postcard' & (all_entries.Ranking > 60
    # 13 Type, 'quicknotes'
    # 14 Place, 'Berlijn' & all_entries.Ranking > 1;
    # 15 Sold, 'y'
    # 16 Mains >= 1 & strcmp(all_entries.Sold, 'n'
    # 17 Type, 'assembly'


    # Default selection: MATLAB case 16
    if selection is None:
        selection = (
            (all_entries["mainline"] == 1) &
            (all_entries["sold"].astype(str).str.strip() == "y")
        )

    # Select complete database rows
    entries = all_entries.loc[selection].copy().reset_index(drop=True)

    image_out_path.mkdir(parents=True, exist_ok=True)

    catalogue_lines = []

    for idx, row in entries.iterrows():

        filename = str(row["filename"])
        source_file = image_source_path / filename
        destination_file = image_out_path / filename

        # Copy image if necessary
        if overwrite or not destination_file.exists():
            if not source_file.exists():
                raise FileNotFoundError(source_file)

            shutil.copy2(source_file, destination_file)

        # Build catalogue line
        if write_cat:
            artwork_name = filename[11:-4]
            year = filename[:4]

            catline = (
                f'{idx + 1} "{artwork_name}" '
                f'{row["technique"]}; '
                f'{row["length"]}x{row["height"]}cm '
                f'({year})'
            )

            catalogue_lines.append(catline)

            print(catline)

    # Write catalogue
    if write_cat:
        catalogue_file = image_out_path / "catalogue.txt"

        with open(catalogue_file, "w", encoding="utf-8") as f:
            f.write("\n".join(catalogue_lines))

    print(f"\nSelected {len(entries)} artworks.")
    print(f"Output directory: {image_out_path}")

    return entries
