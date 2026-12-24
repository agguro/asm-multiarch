#!/usr/bin/env python3
"""Check M7 allocation, M4 SRAM4 bounds, stack and absent OpenAMP code."""
import re
import struct
import subprocess
import sys
from pathlib import Path

START, MAILBOX_END, END = 0x38000000, 0x38000500, 0x38004000
SECTION = re.compile(r'^\s*\d+\s+(\S+)\s+([0-9a-fA-F]+)\s+([0-9a-fA-F]+)\s+')


def allocated(text):
    lines = text.splitlines()
    result = []
    for line, flags in zip(lines, lines[1:]):
        m = SECTION.match(line)
        if m and re.search(r'\bALLOC\b', flags):
            name, size, address = m.groups()
            size, address = int(size, 16), int(address, 16)
            if size:
                result.append((name, address, address + size))
    if not result:
        raise ValueError("No allocated sections found")
    return result


def overlaps(start, end, lower, upper):
    return start < upper and end > lower


def validate(m7, m4, symbols, sp):
    for name, a, b in m7:
        if overlaps(a, b, START, END):
            raise ValueError(f"M7 section {name} overlaps M4 SRAM4: {a:#x}..{b:#x}")
    # Core linker defines __OPENAMP_region_* unconditionally, but this
    # example must not link any executable OpenAMP/RPMsg implementation.
    for line in symbols.splitlines():
        if re.search(r'\s[tTwW]\s+', line) and re.search(
                r'\b(?:OPENAMP_|openamp_|rpmsg_|rproc_virtio_|MX_OPENAMP_)', line):
            raise ValueError("OpenAMP/RPMsg code present; SRAM4 ownership unsafe: " + line)
    for name, a, b in m4:
        if 0x08100000 <= a and b <= 0x08200000:
            continue
        if not (MAILBOX_END <= a and b <= END - 4096):
            raise ValueError(f"M4 section {name} outside SRAM4 allocation: {a:#x}..{b:#x}")
    if sp != END:
        raise ValueError(f"M4 stack {sp:#x}, expected {END:#x}")


def main():
    objdump, nm, m7, m4, binary = sys.argv[1:]
    def read(*args):
        return subprocess.check_output(args, text=True)
    try:
        sp, = struct.unpack("<I", Path(binary).read_bytes()[:4])
        validate(allocated(read(objdump, "-h", m7)),
                 allocated(read(objdump, "-h", m4)),
                 read(nm, "-C", m7), sp)
    except ValueError as exc:
        sys.exit(str(exc))
    print("M7 and M4 ELF: SRAM4 mailbox/stack reserved, no overlap or OpenAMP code.")


if __name__ == "__main__":
    main()
