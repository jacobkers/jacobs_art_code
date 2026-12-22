from pathlib import Path
from DB_read_art_db import read_art_db
from DB_build_selections import DB0252_Just_Resave_WorkSelection


# Database location
db_path = Path(
    r"C:\Users\jkerssemakers\Dropbox\JK_Art_recent"
    r"\Continuous\2038_ArtDataBaseWebsite"
)

# Read database
all_entries = read_art_db(db_path)

# Image directories
image_source_path = db_path / "DataBase_Works"

image_out_path = Path(
    r"C:\Users\jkerssemakers\Dropbox\JK_Art_recent"
    r"\Continuous\art_code_output\2026_Selected_Works"
)

# Select and export
entries = DB0252_Just_Resave_WorkSelection(
    all_entries=all_entries,
    image_source_path=image_source_path,
    image_out_path=image_out_path,
)