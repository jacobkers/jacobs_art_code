
from pathlib import Path
import shutil
import pandas as pd

import DB_make_catalogue_page


def _format_number(value):
    """Format database numbers without unnecessary decimal zeros."""
    if pd.isna(value):
        return ""
    return f"{float(value):g}"


def DB0252_Just_Resave_WorkSelection(
        all_entries,
        image_source_path,
        image_out_path,
        selection=None,
        output_mode="catalogue",
        page_width_px=3000,
        margin_fraction=0.20,
        write_cat=True,
        overwrite=False,
):
    """
    Select artworks and export either original JPGs or catalogue pages.

    output_mode:
        'raw'       : copy original JPGs
        'catalogue' : create white A4 catalogue pages
    """

    image_source_path = Path(image_source_path)
    image_out_path = Path(image_out_path)

    if output_mode not in ("raw", "catalogue"):
        raise ValueError(
            "output_mode must be 'raw' or 'catalogue'"
        )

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



    # Default selection: unsold, good enough
    if selection is None:
        if 0:
            selection = (
                (pd.to_numeric(all_entries["mainline"], errors="coerce") == 1) &
                (all_entries["sold"].astype(str).str.strip().str.lower() == "y") &
                (pd.to_numeric(all_entries["ranking"], errors="coerce") >= 1.5)
            )
        if 1:
            selection = (
                    (all_entries["acties"].astype(str).str.strip().str.lower() == "e0.na/opwerken") |
                    (all_entries["acties"].astype(str).str.strip().str.lower() == "f0.op lat in de rekken") |
                    (all_entries["acties"].astype(str).str.strip().str.lower() == "f1.aflatten?")
            )



        # Select complete database rows
    entries = all_entries.loc[selection].copy().reset_index(drop=True)

    image_out_path.mkdir(parents=True, exist_ok=True)

    catalogue_lines = []

    for idx, row in entries.iterrows():

        filename = str(row["filename"])
        source_file = image_source_path / filename

        # Catalogue text
        # Equivalent to MATLAB FileName(12:end-4)
        artwork_name = Path(filename).stem[11:]
        year = filename[:4]

        catline = (
            f'{idx + 1} "{artwork_name}" '
            f'{row["technique"]}; '
            f'{_format_number(row["length"])}x'
            f'{_format_number(row["height"])}cm '
            f'({year})'
        )

        catalogue_lines.append(catline)

        # Determine output filename
        if output_mode == "raw":
            output_filename = filename
        else:
            output_filename = "Cat_" + filename

        output_file = image_out_path / output_filename

        # Export image
        if overwrite or not output_file.exists():

            if not source_file.exists():
                raise FileNotFoundError(source_file)

            if output_mode == "raw":

                shutil.copy2(source_file, output_file)

            elif output_mode == "catalogue":

                DB_make_catalogue_page.make_catalogue_page(
                    image_path=source_file,
                    output_path=output_file,
                    catline=catline,
                    page_width_px=page_width_px,
                    margin_fraction=margin_fraction,
                )

        print(catline)

    # Write catalogue text file
    if write_cat:
        catalogue_file = image_out_path / "catalogue.txt"

        with open(catalogue_file, "w", encoding="utf-8") as f:
            f.write("\n".join(catalogue_lines))

    print(f"\nSelected {len(entries)} artworks.")
    print(f"Output mode: {output_mode}")
    print(f"Output directory: {image_out_path}")

    return entries
