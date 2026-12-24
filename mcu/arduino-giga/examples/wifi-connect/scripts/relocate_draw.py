#!/usr/bin/env python3
"""Stage m4-draw constants with this example's mailbox address."""
import re
import sys
from pathlib import Path


def relocate(draw, wifi):
    match = re.search(r'^\.equ WIFI_MAILBOX,\s*(0x[0-9a-fA-F]+)\s*$', wifi, re.M)
    if not match:
        raise ValueError("Missing WIFI_MAILBOX")
    updated, count = re.subn(r'^\.equ DRAW_MAILBOX,\s*0x[0-9a-fA-F]+\s*$',
                             ".equ DRAW_MAILBOX, " + match[1], draw, flags=re.M)
    if count != 1:
        raise ValueError("Expected exactly one DRAW_MAILBOX")
    return updated


if __name__ == "__main__":
    draw, wifi, output = map(Path, sys.argv[1:])
    output.write_text(relocate(draw.read_text(), wifi.read_text()))
