"""Draws the app icon sources from the Epoch artwork (art/epoch.svg).

Run from the project root, then regenerate the platform icons:

    python3 tool/make_icons.py
    dart run flutter_launcher_icons

Needs Pillow. Shapes are drawn at 4x size and scaled down for smooth edges.
Writes to art/icon/:

  icon.png             the artwork, full square (web, Windows, older Android)
  icon_foreground.png  sun and mountain on transparent, for Android adaptive
                       icons; the artwork fills the central 2/3 (the area
                       every launcher mask shows) and the mountain runs on
                       to the bottom edge
  icon_macos.png       the artwork in a rounded square with the standard
                       macOS margin
"""

from pathlib import Path

from PIL import Image, ImageDraw

SKY = (0xAD, 0x42, 0x32, 255)
SUN = (0xE0, 0xE3, 0xD2, 255)
MOUNTAIN = (0x21, 0x20, 0x28, 255)

# Proportions of the 1200x1200 source artwork.
SUN_CENTER = (599.5 / 1200, 457.5 / 1200)
SUN_RADIUS = 91 / 1200
HORIZON = 703 / 1200
PLATEAU = (391 / 1200, 809 / 1200)

SIZE = 1024
SUPERSAMPLE = 4
OUT = Path("art/icon")


def draw_art(draw, left, top, side, bottom_edge):
    """Draws the sun and mountain into the square at (left, top, side).

    The mountain's sides are extended down to y = bottom_edge, which may lie
    below the square.
    """
    cx = left + SUN_CENTER[0] * side
    cy = top + SUN_CENTER[1] * side
    r = SUN_RADIUS * side
    draw.ellipse((cx - r, cy - r, cx + r, cy + r), fill=SUN)

    y0 = top + HORIZON * side
    xl = left + PLATEAU[0] * side
    xr = left + PLATEAU[1] * side
    # The sides run from the plateau to the square's bottom corners.
    slope_l = (left - xl) / (top + side - y0)
    slope_r = (left + side - xr) / (top + side - y0)
    dy = bottom_edge - y0
    draw.polygon(
        [(xl, y0), (xr, y0), (xr + slope_r * dy, bottom_edge),
         (xl + slope_l * dy, bottom_edge)],
        fill=MOUNTAIN,
    )


def render(paint):
    n = SIZE * SUPERSAMPLE
    image = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    paint(image, n)
    return image.resize((SIZE, SIZE), Image.LANCZOS)


def full(image, n):
    draw = ImageDraw.Draw(image)
    draw.rectangle((0, 0, n, n), fill=SKY)
    draw_art(draw, 0, 0, n, n)


def foreground(image, n):
    inset = n / 6
    draw_art(ImageDraw.Draw(image), inset, inset, n - 2 * inset, n)


def macos(image, n):
    # Apple's template: an 824px rounded square centred on a 1024px canvas.
    inset = n * 100 / 1024
    side = n - 2 * inset
    radius = side * 0.225

    mask = Image.new("L", (n, n), 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        (inset, inset, inset + side, inset + side), radius, fill=255)

    art = Image.new("RGBA", (n, n), SKY)
    draw_art(ImageDraw.Draw(art), inset, inset, side, inset + side)
    image.paste(art, (0, 0), mask)


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    render(full).save(OUT / "icon.png")
    render(foreground).save(OUT / "icon_foreground.png")
    render(macos).save(OUT / "icon_macos.png")
    print(f"Wrote icons to {OUT}/")


if __name__ == "__main__":
    main()
