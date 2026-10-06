from PIL import Image
import numpy as np
import colorsys


def get_image_properties(image_path):
    image = Image.open(image_path).convert("RGB")
    arr = np.asarray(image)

    hh, ww = arr.shape[:2]

    red = float(arr[:, :, 0].mean())
    green = float(arr[:, :, 1].mean())
    blue = float(arr[:, :, 2].mean())

    hue = colorsys.rgb_to_hsv(
        red / 255,
        green / 255,
        blue / 255
    )[0]

    red_lo = int(arr[:, :, 0].min())
    red_hi = int(arr[:, :, 0].max())
    green_lo = int(arr[:, :, 1].min())
    green_hi = int(arr[:, :, 1].max())
    blue_lo = int(arr[:, :, 2].min())
    blue_hi = int(arr[:, :, 2].max())

    return {
        "pixel_width": int(ww),
        "pixel_height": int(hh),
        "pixel_aspect_ratio": float(ww / hh),

        "pixel_red": red,
        "pixel_green": green,
        "pixel_blue": blue,
        "pixel_hue": float(hue),

        "pixel_red_Lo": red_lo,
        "pixel_green_Lo": green_lo,
        "pixel_blue_Lo": blue_lo,

        "pixel_red_hi": red_hi,
        "pixel_green_hi": green_hi,
        "pixel_blue_hi": blue_hi,
        "dir": str(image_path.parent),
    }