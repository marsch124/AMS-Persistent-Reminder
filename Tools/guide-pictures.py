#!/usr/bin/env python3
"""Cuts the pictures of "How it works" (0.6) out of the guide screenshots and draws the numbered circles.

1. Take the screenshots on ONE own simulator, once by day and once by night:
     xcrun simctl ui <id> appearance light   (then dark into a second folder)
     TEST_RUNNER_GUIDE_SHOTS=<folder> xcodebuild test-without-building ... \
       -only-testing:AMSPersistentReminderUITests/GuideUITests/testGuidePictures
   Each shot is <name>.png (whole screen, 3 px a point) + <name>.json (frames of named elements, in points).
2. python3 Tools/guide-pictures.py <day folder> <night folder>
   → App/Resources/Guide.xcassets/guide-<part>.imageset (day + night as the dark look, 2 px a point, JPEG).

A circle is placed at an element's top-left corner (key) or at a point (x, y), in points.
Circles: black with white digits by day, white with black digits by night. Invented values only.
"""
import json
import os
import sys

from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "..", "App", "Resources", "Guide.xcassets")
PX = 2          # pixels a point in the app's pictures
R = 11          # circle radius, points

# part: (shot, top, bottom, [(number, key or (x, y))])
PARTS = {
    "reminders": ("reminders", 52, 770, [(1, (20, 152)), (2, (22, 333)), (3, (305, 318)), (4, (82, 708)), (5, (322, 708))]),
    "row": ("row-swiped", 270, 445, [(1, "later"), (2, "pause"), (3, "delete")]),
    "new": ("new", 72, 618, [(1, "title"), (2, "quick"), (3, "day"), (4, "hour"), (5, "summary")]),
    "repeat": ("repeat", 0, 0, [(1, "daily"), (2, "weekdays"), (3, "after"), (4, "none")]),
    "nudging": ("nudging", 0, 0, [(1, "every"), (2, "louder"), (3, "sound"), (4, "stop")]),
    "extras": ("note-link", 0, 0, [(1, "pause"), (2, "pick"), (3, "tick"), (4, "note"), (5, "kind")]),
    "shortcuts": ("shortcuts", 72, 545, [(1, "first"), (2, "load")]),
    "place": ("place", 140, 650, [(1, "switch"), (2, "here"), (3, "map"), (4, "radius"), (5, "when")]),
    "done": ("done", 52, 470, []),
    "settings": ("settings", 52, 0, [(1, "done"), (2, "pause")]),
    "settings-safe": ("settings-safe", 0, 0, [(1, "cloud"), (2, "bring"), (3, "save")]),
}


def font(size):
    for f in ("/System/Library/Fonts/SFNSRounded.ttf", "/System/Library/Fonts/SFNS.ttf", "/System/Library/Fonts/Helvetica.ttc"):
        if os.path.exists(f):
            try:
                return ImageFont.truetype(f, size)
            except OSError:
                pass
    return ImageFont.load_default()


def place_of(spot, frames):
    if isinstance(spot, tuple):
        return spot
    if spot not in frames:
        raise SystemExit(f"no frame for {spot}")
    x, y, w, h = frames[spot]
    return (max(x, R + 2), y)


def cut(folder, name, shot, top, bottom, marks, night, override):
    im = Image.open(os.path.join(folder, shot + ".png")).convert("RGB")
    meta = json.load(open(os.path.join(folder, shot + ".json")))
    frames = meta["frames"]
    frames.update(override)
    w_pt, h_pt = meta["size"]
    scale = im.width / w_pt
    top = top or 0
    bottom = bottom or h_pt
    im = im.resize((int(w_pt * PX), int(h_pt * PX)), Image.LANCZOS)
    d = ImageDraw.Draw(im)
    f = font(int(15 * PX))
    fill, ink = ((255, 255, 255), (0, 0, 0)) if night else ((0, 0, 0), (255, 255, 255))
    for n, spot in marks:
        x, y = place_of(spot, frames)
        cx, cy = x * PX, y * PX
        rr = R * PX
        d.ellipse((cx - rr - 3, cy - rr - 3, cx + rr + 3, cy + rr + 3), fill=ink)
        d.ellipse((cx - rr, cy - rr, cx + rr, cy + rr), fill=fill)
        d.text((cx, cy), str(n), font=f, fill=ink, anchor="mm")
    return im.crop((0, int(top * PX), im.width, int(bottom * PX)))


def main():
    day, night = sys.argv[1], sys.argv[2]
    crops = json.load(open(os.path.join(HERE, "guide-crops.json")))
    os.makedirs(OUT, exist_ok=True)
    with open(os.path.join(OUT, "Contents.json"), "w") as fh:
        json.dump({"info": {"author": "xcode", "version": 1}}, fh, indent=2)
    for name, (shot, top, bottom, marks) in PARTS.items():
        c = crops.get(name, {})
        top, bottom = c.get("top", top), c.get("bottom", bottom)
        folder = os.path.join(OUT, f"guide-{name}.imageset")
        os.makedirs(folder, exist_ok=True)
        files = []
        for look, src in (("light", day), ("dark", night)):
            im = cut(src, name, shot, top, bottom, marks, look == "dark", c.get("points", {}))
            fn = f"guide-{name}-{look}.jpg"
            im.save(os.path.join(folder, fn), quality=80, optimize=True)
            files.append(fn)
        images = [{"idiom": "universal", "filename": files[0]},
                  {"idiom": "universal", "filename": files[1],
                   "appearances": [{"appearance": "luminosity", "value": "dark"}]}]
        with open(os.path.join(folder, "Contents.json"), "w") as fh:
            json.dump({"images": images, "info": {"author": "xcode", "version": 1}}, fh, indent=2)
        print(name, im.size)


if __name__ == "__main__":
    main()
