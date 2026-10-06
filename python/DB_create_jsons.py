from pathlib import Path
import pandas as pd
import json
from pathlib import Path
from DB_get_image_props import get_image_properties

def build_jsons(in_path):
    """
    #collect info for each image
    """
    in_path = Path(in_path)
    excel_dir = in_path / "Jacob KerssemakersArtDatabase.xlsx"
    images_dir = in_path / "DataBase_Works"
    stories_dir = in_path / "DataBase_Stories"
    output_dir = Path(in_path / "DataBase_Jsons")
    output_dir.mkdir(exist_ok=True)
    df = pd.read_excel(excel_dir)

    for _, row in df.iterrows():
        filename = row["filename"]
        print(filename)
        # Start with filename
        data = {
            "filename": filename,
        }

        # Add story as second field
        story_file = stories_dir / f"{Path(filename).stem}.txt"
        if story_file.exists():
            data["Story"] = story_file.read_text(encoding="utf-8")
        else:
            data["Story"] = None

        # Add the Excel properties
        for key, value in row.items():
            if key != "filename":
                data[key] = value

        # Add image properties
        image_props = get_image_properties(images_dir / filename)
        data.update(image_props)

        # Save
        with open(output_dir / f"{Path(filename).stem}.json", "w", encoding="utf-8") as f:
            json.dump(data, f, indent=2, ensure_ascii=False)

if __name__ == "__main__":
    #contains DB, images, stories:
    db_path=r"C:\Users\jkerssemakers\Dropbox\JK_Art_recent\Continuous\2038_ArtDataBaseWebsite"

    build_jsons(db_path)