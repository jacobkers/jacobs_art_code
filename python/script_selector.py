
from pathlib import Path
import importlib

import DB_read_art_db
import DB_build_selections

importlib.reload(DB_read_art_db)
importlib.reload(DB_build_selections)


# Paths
db_path = Path(
    r"C:\Users\jkerssemakers\Dropbox\JK_Art_recent"
    r"\Continuous\2038_ArtDataBaseWebsite"
)

image_source_path = db_path / "DataBase_Works"

image_out_path = Path(
    r"C:\Users\jkerssemakers\Dropbox\JK_Art_recent"
    r"\Continuous\art_code_output\2026_Selected_Works"
)


# Read database
all_entries = DB_read_art_db.read_art_db(db_path)


# Select output mode
output_mode = "catalogue"   # or "raw"


# Export
entries = DB_build_selections.DB0252_Just_Resave_WorkSelection(
    all_entries=all_entries,
    image_source_path=image_source_path,
    image_out_path=image_out_path,
    output_mode=output_mode,
    page_width_px=3000,
    margin_fraction=0.1,
    overwrite=True,
)
