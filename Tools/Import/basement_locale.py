"""Produce Locale.xlsx rows for the lower floors, starting with the Big5 SWF transcription."""

import json
from pathlib import Path
from opencc import OpenCC

LOCALE = Path(__file__).resolve().parents[1] / "Locale"
SIMPLIFIED = OpenCC("t2s")
# Only the item/badge names within these dynamic Flash pickup fields have
# the Easter-egg spelling. The following instructions and numbers stay legible.
DYNAMIC_NAMES = {
    "DEPTH_MYSTIC_KEY": ("神秘之匙",),
    "DEPTH_DOOR_GIFT": ("隨意門",),
    "DEPTH_SAGE_II": ("增幅器", "賢者之証"),
    "DEPTH_BRAVE_III": ("增幅器", "勇者之証"),
    "DEPTH_AMULET": ("魔法護符",),
}


def as_windows_gbk(original):
    # GB18030 includes the two-byte CP936 private-use mappings missing from
    # Python's strict gbk codec. No four-byte sequences are produced by Big5.
    return original.encode("cp950").decode("gb18030")


def rows():
    maps = json.loads((LOCALE / "maps.json").read_text())
    names = [f"TOWER_BASEMENT_{i:02}" for i in range(1, 26)]
    names += [f"TOWER_MAGIC_{i:02}" for i in range(6, 10)]
    names += [f"MagicChamber{i:02}" for i in range(6, 10)]
    for key in names:
        yield [key, maps[key], as_windows_gbk(maps[key])]
    for file in ("basement", "credits"):
        for key, original in json.loads((LOCALE / f"{file}.json").read_text()).items():
            chinese = SIMPLIFIED.convert(original)
            egg = chinese
            for name in DYNAMIC_NAMES.get(key, ()):
                assert name in original
                egg = egg.replace(SIMPLIFIED.convert(name), as_windows_gbk(name))
            yield [key, chinese, egg]


if __name__ == "__main__":
    print(json.dumps(list(rows()), ensure_ascii=False))
