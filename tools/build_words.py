"""Builds design/words/valid.txt from the ENABLE list and checks the hand-picked lists.

Usage: python tools/build_words.py <path to enable1.txt>
- valid.txt  : every ENABLE word of length MIN_LEN..MAX_LEN (what she may guess)
- answers.txt: hand-picked daily answers (edit by hand); reported if any aren't in ENABLE
- special.json words are always valid, any length (checked by the game, not here)
"""
import io
import json
import os
import sys

MIN_LEN, MAX_LEN = 3, 8
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "design", "words")


def main(src: str) -> None:
    words = sorted({w.strip().lower() for w in io.open(src, encoding="utf-8")
                    if w.strip().isalpha() and w.strip().isascii()})
    keep = [w for w in words if MIN_LEN <= len(w) <= MAX_LEN]
    with io.open(os.path.join(ROOT, "valid.txt"), "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(keep) + "\n")
    print(f"valid.txt: {len(keep)} words ({MIN_LEN}-{MAX_LEN} letters)")

    valid = set(keep)
    answers = [w.strip().lower() for w in io.open(os.path.join(ROOT, "answers.txt"), encoding="utf-8")
               if w.strip() and not w.startswith("#")]
    bad = [w for w in answers if w not in valid]
    dupes = sorted({w for w in answers if answers.count(w) > 1})
    wrong_len = [w for w in answers if len(w) != 5]
    if wrong_len:
        print(f"answers.txt: not 5 letters: {wrong_len}")
    print(f"answers.txt: {len(answers)} words; not in dictionary: {bad or 'none'}; duplicates: {dupes or 'none'}")

    special = json.load(io.open(os.path.join(ROOT, "special.json"), encoding="utf-8"))
    print(f"special.json: {len(special.get('words', []))} special words")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    main(sys.argv[1])
