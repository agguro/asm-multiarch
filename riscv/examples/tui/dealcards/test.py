"""Check exact fixed-tick decks and live permutation invariants."""
from pathlib import Path
import os
import subprocess
import sys
import tempfile

binary = Path(sys.argv[1]).resolve()
archive = sys.argv[2] == "archive"
fixed = sys.argv[3] == "fixed"
ordered = list(range(1, 53))


def swaps(allow_self):
    cards = ordered.copy()
    for i in range(51, 0, -1):
        j = (73 >> 3) % (i + allow_self)
        cards[i], cards[j] = cards[j], cards[i]
    return cards


def merge(cards):
    if len(cards) < 2:
        return cards
    mid = len(cards) // 2
    cards = merge(cards[:mid]) + merge(cards[mid:])
    for i in reversed(range(len(cards))):
        cards[i], cards[mid] = cards[mid], cards[i]
    return cards


def check(output):
    if archive:
        deck = list(map(int, output.split()))
        assert sorted(deck) == ordered
        assert output == "".join(f"{n:02} " for n in deck) + "\n"
        if fixed:
            assert deck == [52] + ordered[:-1]
        return
    sections = output.removesuffix("\n").split("\n\n")
    titles = ["Original Deck:", "Fisher-Yates Shuffle:",
              "Sattolo Cycle (Every card moves):", "Merge Shuffle (Recursive):"]
    assert len(sections) == len(titles)
    decks = []
    for section, title in zip(sections, titles):
        header, rows = section.split("\n", 1)
        assert title == header
        deck = list(map(int, rows.split()))
        assert sorted(deck) == ordered
        assert rows == "\n".join("".join(f"{n:2} " for n in deck[i:i+13])
                                 for i in range(0, 52, 13))
        decks.append(deck)
    assert output.endswith("\n") and decks[0] == ordered
    seen = set()
    card = 1
    while card not in seen:
        seen.add(card)
        card = decks[2][card - 1]
    assert card == 1 and len(seen) == 52
    if fixed:
        assert decks[1:] == [swaps(True), swaps(False), merge(ordered)]


with tempfile.TemporaryDirectory() as work:
    os.chdir(work)
    for _ in range(1 if fixed else 8):
        check(subprocess.check_output([sys.argv[4], "-L", sys.argv[5], binary], env={}, timeout=3).decode("ascii"))
    with open(os.devnull, "rb") as readonly:
        assert subprocess.run([sys.argv[4], "-L", sys.argv[5], binary], env={}, stdout=readonly, timeout=3).returncode == 1
print(binary, "deck and failed output checks passed")
