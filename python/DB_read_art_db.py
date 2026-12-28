
from pathlib import Path
import pandas as pd


def read_art_db(in_path):
    """
    Collect all database information.
    """
    in_path = Path(in_path)
    excel_dir = in_path / "Jacob KerssemakersArtDatabase.xlsx"
    df = pd.read_excel(excel_dir)

    return df