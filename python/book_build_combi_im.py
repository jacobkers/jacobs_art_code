
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont


def build_combi_im(
    annot=None,
    load_im=None,
    pixperlane=300,
    ww_canvas_lns=15,
    DB_props_thisim=None,
    IM_field_thisim=None,
    IM_props_thisim=None,
    *,
    show_label=True,
    show_text=True,
    show_story_color=True,
    show_border=True,
    show_sold=True,
    show_story_indicator=True,
    show_context_color=True,
    show_preview=None,
):
    """
    Build a combined artwork image and vertical annotation panel.

    Parameters
    ----------
    annot : str
        Artwork annotation, e.g. 'Fig.1.1-H2.1'.

    load_im : ndarray or PIL image
        Artwork image.

    pixperlane : int
        Number of pixels per lane.

    ww_canvas_lns : float
        Maximum canvas width in strip units.

    DB_props_thisim, IM_field_thisim, IM_props_thisim : dict or pandas Series
        Artwork and image properties.

    show_label : bool
        Show annotation panel.

    show_text : bool
        Add artwork description below the image.

    show_story_color : bool
        Add the color-coded information to the annotation panel.

    show_border : bool
        Add type-specific borders.

    show_sold : bool
        Show sold indication.

    show_story_indicator : bool
        Show indication that a box story exists.

    show_context_color : bool
        Use context color coding.

    show_preview : bool or None
        Display a preview. None means preview only for test mode.

    Returns
    -------
    numpy.ndarray
        Combined RGB image, uint8.
    """

    # ---------------------------------------------------------
    # 1. Test mode (equivalent to MATLAB nargin < 2)
    # ---------------------------------------------------------

    test_mode = load_im is None

    if test_mode:
        annot = 'Fig.1.1-H2.1'
        load_im = np.full((30, 255, 3), 100, dtype=np.uint8)
        load_im[:, :, 0] = 0

        DB_props_thisim = {
            'FileNames': 'Test Image.jpg',
            'Height': 30,
            'Length': 255,
            'Sold': 1,
            'Place': 'Den Haag',
            'Technique': 'Oil/Acrylic',
            'Lanes_to_cover': 1,
        }

        IM_props_thisim = {
            'types': 'A',
            'Red': 195.95,
            'Green': 175.72,
            'Blue': 166.31,
            'hasboxstory': 1,
        }

        IM_field_thisim = {
            'aspectratios': 1.3971,
            'context_colors_R': 190,
            'context_colors_G': 210,
            'context_colors_B': 255,
            'context_section': 'Bijvangst',
            'heights_art': 1111,
            'heights_framestrip': 25,
            'widths_annot_norm': 0.2,
        }

        ww_canvas_lns = 16.6

    DB_props_thisim = DB_props_thisim or {}
    IM_props_thisim = IM_props_thisim or {}
    IM_field_thisim = IM_field_thisim or {}

    # ---------------------------------------------------------
    # 2. Small utility functions
    # ---------------------------------------------------------

    def get(data, key, default=None):
        """Read a value from a dict or pandas Series."""
        if data is None:
            return default
        try:
            value = data[key]
            if value is None:
                return default
            return value
        except (KeyError, TypeError, IndexError):
            return default

    def as_bool(value):
        if isinstance(value, str):
            return value.lower() in ('y', 'yes', 'true', '1')
        return bool(value)

    def get_font(size):
        """Use a standard font, with a fallback."""
        try:
            return ImageFont.truetype("arial.ttf", size)
        except OSError:
            try:
                return ImageFont.truetype("DejaVuSans.ttf", size)
            except OSError:
                return ImageFont.load_default()

    def resize_to_height(im, height):
        width = round(im.width * height / im.height)
        return im.resize((width, height), Image.Resampling.LANCZOS)

    # ---------------------------------------------------------
    # 3. Read artwork properties
    # ---------------------------------------------------------

    art_type = get(IM_props_thisim, 'types', 'A')
    if isinstance(art_type, (list, tuple, np.ndarray)):
        art_type = art_type[0]

    sold = as_bool(get(DB_props_thisim, 'Sold', False))

    has_story = as_bool(
        get(IM_props_thisim, 'hasboxstory', False)
    )

    stripunits = float(
        get(DB_props_thisim, 'Lanes_to_cover', 1)
    )

    true_size = (
        get(DB_props_thisim, 'Height', 0),
        get(DB_props_thisim, 'Length', 0),
    )

    # ---------------------------------------------------------
    # 4. Convert artwork to RGB
    # ---------------------------------------------------------

    if isinstance(load_im, Image.Image):
        art = load_im.convert('RGB')
    else:
        array = np.asarray(load_im)

        if array.dtype != np.uint8:
            array = np.clip(array, 0, 255).astype(np.uint8)

        if array.ndim == 2:
            art = Image.fromarray(array).convert('RGB')
        elif array.shape[2] == 1:
            art = Image.fromarray(array[:, :, 0]).convert('RGB')
        else:
            art = Image.fromarray(array[:, :, :3]).convert('RGB')

    original_height = art.height

    # Scale artwork to its intended height.
    target_height = round(stripunits * pixperlane)
    art = resize_to_height(art, target_height)

    # ---------------------------------------------------------
    # 5. Type-specific processing
    # ---------------------------------------------------------

    if art_type == 'D':
        art = art.convert('L').convert('RGB')

    if show_border and art_type == 'X':
        draw = ImageDraw.Draw(art)
        for i in range(4):
            draw.rectangle(
                [i, i, art.width - 1 - i, art.height - 1 - i],
                outline=(0, 0, 255)
            )

    # ---------------------------------------------------------
    # 6. Adapt oversized images
    # ---------------------------------------------------------

    annotation_width = round(
        get(IM_field_thisim, 'widths_annot_norm', 0.056848)
        * pixperlane
    ) if show_label else 0

    max_width = ww_canvas_lns * pixperlane
    available_width = max_width - annotation_width

    width_limit = available_width - 0.5 * pixperlane

    # Width of artwork expressed in strip units.
    effective_width = stripunits * art.width / art.height

    trueheightadapt_factor = 1.0

    if effective_width > width_limit / pixperlane:
        # Add white strips above and below to reduce effective width.
        new_height = round(
            art.width * pixperlane / width_limit
        )

        extra_height = max(0, new_height - art.height)

        top = extra_height // 2
        bottom = extra_height - top

        padded = Image.new(
            'RGB', (art.width, art.height + extra_height), 'white'
        )
        padded.paste(art, (0, top))

        trueheightadapt_factor = padded.height / original_height

        art = resize_to_height(padded, target_height)

    # ---------------------------------------------------------
    # 7. Build annotation panel
    # ---------------------------------------------------------

    label_width = max(1, annotation_width)
    label_height = art.height

    label = Image.new(
        'RGB', (label_width, label_height), 'white'
    )

    if show_label and art_type not in ('L', 'D'):

        draw = ImageDraw.Draw(label)

        # Vertical annotation text.
        font_size = max(12, round(0.10 * pixperlane))
        font = get_font(font_size)

        # Rotate a text image to make vertical text.
        text = str(annot or '')
        bbox = draw.textbbox((0, 0), text, font=font)

        text_im = Image.new(
            'RGBA',
            (bbox[2] - bbox[0] + 8, bbox[3] - bbox[1] + 8),
            (255, 255, 255, 0)
        )

        ImageDraw.Draw(text_im).text(
            (4 - bbox[0], 4 - bbox[1]),
            text,
            fill='black',
            font=font
        )

        text_im = text_im.rotate(90, expand=True)

        # Fit vertically in panel.
        if text_im.height > label_height - 10:
            scale = (label_height - 10) / text_im.height
            text_im = text_im.resize((
                max(1, round(text_im.width * scale)),
                max(1, round(text_im.height * scale))
            ))

        x = max(0, (label_width - text_im.width) // 2)
        y = max(0, (label_height - text_im.height) // 2)

        label.paste(text_im, (x, y), text_im)

    # ---------------------------------------------------------
    # 8. Add story and context color coding
    # ---------------------------------------------------------

    if (
        show_label
        and show_story_color
        and art_type not in ('D', 'L')
    ):

        colorbar_width = max(1, label_width // 15)

        context_rgb = (
            int(get(IM_field_thisim, 'context_colors_R', 190)),
            int(get(IM_field_thisim, 'context_colors_G', 210)),
            int(get(IM_field_thisim, 'context_colors_B', 255)),
        )

        draw = ImageDraw.Draw(label)

        # Right-hand color strip.
        x0 = label_width - colorbar_width

        if show_context_color:
            draw.rectangle(
                [x0, 0, label_width - 1, label_height - 1],
                fill=context_rgb
            )

        if show_story_indicator and has_story:
            draw.rectangle(
                [x0, colorbar_width,
                 label_width - 1, label_height - 1],
                fill=(255, 255, 0)
            )

        if show_sold and sold:
            draw.rectangle(
                [x0, 0, label_width - 1, colorbar_width - 1],
                fill=(255, 0, 0)
            )

        # Thin black line along the left edge of the strip.
        if show_context_color:
            draw.line(
                [(x0, 0), (x0, label_height)],
                fill='black',
                width=1
            )

    # ---------------------------------------------------------
    # 9. Combine artwork and annotation panel
    # ---------------------------------------------------------

    if show_label:
        combined = Image.new(
            'RGB',
            (label.width + art.width, art.height),
            'white'
        )
        combined.paste(label, (0, 0))
        combined.paste(art, (label.width, 0))
    else:
        combined = art.copy()

    # ---------------------------------------------------------
    # 10. Add descriptive text
    # ---------------------------------------------------------

    if show_text and art_type == 'A':

        draw = ImageDraw.Draw(combined)

        filename = get(DB_props_thisim, 'FileNames', '')

        description = (
            f"{true_size[0]}x{true_size[1]} cm"
            f"  {get(DB_props_thisim, 'Place', '')}"
        )

        if filename:
            description = str(filename)

        font_size = max(12, round(0.085 * pixperlane))
        font = get_font(font_size)

        # Place text near the bottom of the artwork.
        x = label.width if show_label else 0
        y = max(0, combined.height - round(1.75 * font_size))

        draw.text(
            (x + 5, y),
            description,
            fill='black',
            font=font
        )

    # ---------------------------------------------------------
    # 11. Return image
    # ---------------------------------------------------------

    outim = np.asarray(combined, dtype=np.uint8)

    if show_preview is None:
        show_preview = test_mode

    if show_preview:
        combined.show()

    return outim
