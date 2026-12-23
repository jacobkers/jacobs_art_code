
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont, ImageOps


def make_catalogue_page(
        image_path,
        output_path,
        catline,
        page_width_px=1500,
        margin_fraction=0.10,
        font_size=None,
        quality=95,
):
    """
    Create an A4 landscape catalogue page.

    The original artwork is fitted proportionally onto a white canvas.
    A catalogue line is printed underneath it.

    Parameters
    ----------
    image_path : str or Path
        Original artwork.

    output_path : str or Path
        Destination JPG filename.

    catline : str
        Catalogue text printed underneath the artwork.

    page_width_px : int
        Width of the A4 canvas in pixels.

    margin_fraction : float
        Minimum margin as fraction of canvas width/height.
        0.20 means 20% on each side.

    font_size : int or None
        Caption font size in pixels. None = automatic.

    quality : int
        JPG quality.
    """

    image_path = Path(image_path)
    output_path = Path(output_path)

    # A4 landscape: 297 x 210 mm
    page_height_px = round(page_width_px * 100 / 297)

    canvas = Image.new(
        "RGB",
        (page_width_px, page_height_px),
        "white"
    )

    # Load original artwork
    artwork = Image.open(image_path)
    artwork = ImageOps.exif_transpose(artwork).convert("RGB")

    # Margins
    margin_x = round(page_width_px * margin_fraction)
    margin_y = round(page_height_px * margin_fraction)

    # Caption font
    if font_size is None:
        font_size = max(12, round(page_width_px * 0.012))

    # Find a suitable font
    try:
        font = ImageFont.truetype("arial.ttf", font_size)
    except OSError:
        try:
            font = ImageFont.truetype("DejaVuSans.ttf", font_size)
        except OSError:
            font = ImageFont.load_default()

    draw = ImageDraw.Draw(canvas)

    # Reduce font size if necessary to fit the catalogue line
    max_text_width = page_width_px - 2 * margin_x

    while draw.textbbox((0, 0), catline, font=font)[2] > max_text_width:
        font_size -= 1
        if font_size <= 8:
            break

        try:
            font = ImageFont.truetype("arial.ttf", font_size)
        except OSError:
            font = ImageFont.truetype("DejaVuSans.ttf", font_size)

    # Determine caption dimensions
    text_bbox = draw.textbbox((0, 0), catline, font=font)
    text_height = text_bbox[3] - text_bbox[1]

    # Reserve space underneath the artwork
    caption_gap = round(page_height_px * 0.02)
    caption_bottom = page_height_px - margin_y
    caption_y = caption_bottom - text_height

    # Available artwork area
    artwork_top = margin_y
    artwork_bottom = caption_y - caption_gap

    max_artwork_width = page_width_px - 2 * margin_x
    max_artwork_height = artwork_bottom - artwork_top

    # Rescale proportionally
    scale = min(
        max_artwork_width / artwork.width,
        max_artwork_height / artwork.height
    )

    new_width = round(artwork.width * scale)
    new_height = round(artwork.height * scale)

    artwork = artwork.resize(
        (new_width, new_height),
        Image.Resampling.LANCZOS
    )

    # Center artwork in available area
    x = (page_width_px - new_width) // 2
    y = artwork_top + (max_artwork_height - new_height) // 2

    canvas.paste(artwork, (x, y))

    draw.rectangle(
        [x, y, x + new_width - 1, y + new_height - 1],
        outline="black",
        width=2
    )

    # Center catalogue line underneath
    text_width = text_bbox[2] - text_bbox[0]

    text_x = (page_width_px - text_width) // 2
    draw.text(
        (text_x, caption_y - text_bbox[1]),
        catline,
        fill="black",
        font=font
    )

    # Save
    output_path.parent.mkdir(parents=True, exist_ok=True)

    canvas.save(
        output_path,
        "JPEG",
        quality=quality
    )

    return output_path
