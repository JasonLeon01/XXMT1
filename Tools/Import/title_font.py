"""Rebuild the OFL title lettering from Ma Shan Zheng using fontTools.

Run this script without arguments to reproduce the shipped font. To build from
a local MaShanZheng-Regular.ttf (e.g. after editing the Chinese menu text), pass
the font path as its sole argument. The project font fallback handles glyphs
outside this deliberately small subset at runtime.
"""

import argparse
import hashlib
import io
import json
import subprocess
from pathlib import Path

from fontTools import subset
from fontTools.ttLib import TTFont

ROOT = Path(__file__).resolve().parents[2]
# Google Fonts' TTF distribution of Ma Shan Zheng v2.003 for the two captions.
SOURCE = (
    "https://fonts.gstatic.com/l/font?"
    "kit=NaPecZTRCLxvwo41b4gvzkXaRMT0Eay26Sp8HPrYTXdoHtx4HPaYzstfiknpG0g&skey=13c999d73b164fc8&v=v18"
)
SOURCE_SHA256 = "f4d48f35f431d661d5d7dbcb06ed8d00cfa8f864031889eac0ad068289c3b6e9"


def caption(source, key):
    return json.loads((ROOT / "Tools/Locale" / source).read_text(encoding="utf-8"))[key]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path, nargs="?")
    args = parser.parse_args()
    if args.source:
        data = args.source.read_bytes()
    else:
        data = subprocess.check_output(["curl", "--fail", "--silent", "--show-error", "--location", "--max-time", "45", SOURCE])
        if hashlib.sha256(data).hexdigest() != SOURCE_SHA256:
            raise ValueError("The upstream font has changed. Check the source before updating the pinned digest.")

    text = " " + caption("ui.json", "TITLE_LOAD") + caption("title_settings.json", "TITLE_GAME_SETTINGS")
    with TTFont(io.BytesIO(data), recalcTimestamp=False) as font:
        if font["name"].getDebugName(6) != "MaShanZheng-Regular":
            raise ValueError("Expected the MaShanZheng-Regular face.")
        missing = sorted(set(text) - {chr(code) for code in font.getBestCmap()})
        if missing:
            raise ValueError(f"Supply a full source font containing these characters: {''.join(missing)}")
        subsetter = subset.Subsetter()
        subsetter.populate(text=text)
        subsetter.subset(font)
        font.save(ROOT / "Assets/Fonts/MaShanZheng-Title.ttf")


if __name__ == "__main__":
    main()
