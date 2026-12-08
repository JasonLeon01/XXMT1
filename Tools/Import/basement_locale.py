"""Produce Locale.xlsx rows for the lower floors, starting with the Big5 SWF transcription."""

import json
from pathlib import Path
from opencc import OpenCC

LOCALE = Path(__file__).resolve().parents[1] / "Locale"
SIMPLIFIED = OpenCC("t2s")
# Flash assigns the complete pickup message to the dynamic itemname field.
DYNAMIC_PICKUPS = {
    "DEPTH_MYSTIC_KEY", "DEPTH_DOOR_GIFT", "DEPTH_SAGE_II", "DEPTH_BRAVE_III", "DEPTH_AMULET",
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
            egg = as_windows_gbk(original) if key in DYNAMIC_PICKUPS else chinese
            yield [key, chinese, egg]


if __name__ == "__main__":
    print(json.dumps(list(rows()), ensure_ascii=False))
