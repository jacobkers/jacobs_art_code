from pathlib import Path
import pandas as pd

# import importlib
# import DB_check_consistency as dbmodule
# importlib.reload(dbmodule)
# in_path = r"C:\Users\jkerssemakers\Dropbox\JK_Art_recent\Continuous\2038_ArtDataBaseWebsite"
# not_found_in_directory, not_entered_in_excel = (dbmodule.db012_check_database_consistency(in_path))

def build_jsons(in_path):
    """
    """

    in_path = Path(in_path)
    excel_path = in_path / "Jacob KerssemakersArtDatabase.xlsx"
    image_source_path = in_path / "DataBase_Works"
    story_source_path = in_path / "DataBase_Stories"



    file_names = [
        path.name
        for path in image_source_path.glob("*.jpg")
    ]

    # ------------------------------------------------------------------
    # 2. Read Excel database
    # ------------------------------------------------------------------

    df = pd.read_excel(excel_path)

    excel_names = df["filename"].dropna().astype(str).tolist()

    # ------------------------------------------------------------------
    # 3. Check Excel entries that have no corresponding file
    # ------------------------------------------------------------------

    file_name_set = set(file_names)
    excel_name_set = set(excel_names)

    not_found_in_directory = [
        name
        for name in excel_names
        if name not in file_name_set
    ]

    print("Not found in directory:")
    for name in not_found_in_directory:
        print(name)

    # ------------------------------------------------------------------
    # 4. Check files that have no corresponding Excel entry
    # ------------------------------------------------------------------

    not_entered_in_excel = [
        name
        for name in file_names
        if name not in excel_name_set
    ]

    print("\nNot found in Excel list:")
    for name in not_entered_in_excel:
        print(name)

    print(f"\nNumber of files not entered in Excel: "
          f"{len(not_entered_in_excel)}")

    return not_found_in_directory, not_entered_in_excel

if __name__ == "__main__":
    #contains DB, images, stories:
    db_path=r"C:\Users\jkerssemakers\Dropbox\JK_Art_recent\Continuous\2038_ArtDataBaseWebsite"

    not_found_in_directory, not_entered_in_excel = build_jsons(db_path)