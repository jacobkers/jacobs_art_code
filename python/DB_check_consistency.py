from pathlib import Path
import pandas as pd

# import importlib
# import DB_check_consistency as dbmodule
# importlib.reload(dbmodule)
# in_path = r"C:\Users\jkerssemakers\Dropbox\JK_Art_recent\Continuous\2038_ArtDataBaseWebsite"
# not_found_in_directory, not_entered_in_excel = (dbmodule.db012_check_database_consistency(in_path))

def db012_check_database_consistency(in_path):
    """
    Check consistency between the artwork JPG files and the Excel database.

    Checks:
    1. Excel entries for which no corresponding JPG file exists.
    2. JPG files for which no corresponding Excel entry exists.

    Parameters
    ----------
    in_path : str or Path
        Directory containing:
            DataBase_Works/
            Jacob KerssemakersArtDatabase.xlsx
    """

    in_path = Path(in_path)

    image_source_path = in_path / "DataBase_Works"
    excel_path = in_path / "Jacob KerssemakersArtDatabase.xlsx"

    # ------------------------------------------------------------------
    # 1. List all JPG files
    # ------------------------------------------------------------------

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

    # ------------------------------------------------------------------
    # 5. Show different representations of unregistered files
    # ------------------------------------------------------------------

    #if not_entered_in_excel:
    #    list_dates_or_names_or_dirs(not_entered_in_excel)

    return not_found_in_directory, not_entered_in_excel


def list_dates_or_names_or_dirs(listing):
    """
    Display four representations of each filename.

    Equivalent to the MATLAB List_dates_or_names_or_dirs() function.

    Option 1: filename without .jpg
    Option 2: complete filename
    Option 3: first 10 characters
    Option 4: first 4 characters
    """

    for option in range(1, 5):

        for filename in listing:

            if option == 1:
                to_list = filename[:-4]

            elif option == 2:
                to_list = filename

            elif option == 3:
                to_list = filename[:10]

            elif option == 4:
                to_list = filename[:4]

            print(to_list)

        print()