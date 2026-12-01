"""Recover the original text from FFDec static glyph records and edit fields."""
import argparse
from pathlib import Path


def decode_text(source, big5_texts=None):
    raw = source.read_bytes()
    try:
        packed = raw.decode("utf-8")
    except UnicodeDecodeError:
        # FFDec's default export of EditText 1715 substitutes some bytes before
        # writing. Re-exporting the SWF with -charset Big5 preserves those glyphs.
        if big5_texts is None:
            raise ValueError(f"{source.name} needs the -charset Big5 text export")
        return (big5_texts / source.name).read_text(encoding="utf-8")
    # Static DefineText records contain the numeric code from the embedded
    # Big5 font's code table, stored in the original export as one codepoint.
    return "".join(c if ord(c) < 128 else ord(c).to_bytes(2, "big").decode("cp950")
                   for c in packed)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("exports", type=Path, help="Original FFDec export (default charset)")
    parser.add_argument("text_output", type=Path)
    parser.add_argument("--big5-texts", type=Path, required=True,
                        help="Text directory exported from the same SWF with -charset Big5")
    args = parser.parse_args()
    args.text_output.mkdir(parents=True, exist_ok=True)
    for source in sorted((args.exports / "texts").glob("*.txt")):
        (args.text_output / source.name).write_text(decode_text(source, args.big5_texts), encoding="utf-8")


if __name__ == "__main__":
    main()
