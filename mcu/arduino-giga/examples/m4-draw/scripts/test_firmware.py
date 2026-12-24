#!/usr/bin/env python3
"""Compare original M4 assembly under qemu-arm with reference framebuffer."""
import argparse
from pathlib import Path
import subprocess
import tempfile

from test_model import CASES, render

ROOT=Path(__file__).resolve().parents[1]

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--cross", default="arm-none-eabi-",
                        help="GNU ARM toolchain prefix (including trailing '-')")
    parser.add_argument("--qemu", default="qemu-arm")
    args=parser.parse_args()
    with tempfile.TemporaryDirectory(prefix="m4-draw-test-") as directory:
        build=Path(directory)
        objects=[]
        for i,source in enumerate(("src/m4.s","src/primitives.m4.s","scripts/qemu_harness.s")):
            obj=build/f"{i}.o"
            subprocess.run([args.cross+"as","-mcpu=cortex-m4","-mthumb","-o",str(obj),source],
                           cwd=ROOT,check=True)
            objects.append(str(obj))
        image=build/"test.elf"
        subprocess.run([args.cross+"ld","-Ttext=0x100000","-e","_start","-o",str(image),*objects],
                       cwd=ROOT,check=True)
        for width in (480,800):
            for i,commands in enumerate(CASES):
                expected=render(commands,width)
                actual=subprocess.run([args.qemu,"-cpu","cortex-a15",str(image),str(width),*commands],
                                      check=True,stdout=subprocess.PIPE,timeout=60).stdout
                if actual!=expected:
                    first=next((i for i,(a,b) in enumerate(zip(actual,expected)) if a!=b),
                               min(len(actual),len(expected)))
                    raise SystemExit(f"FAIL native width {width}, case {i+1}, byte {first}; "
                                     f"expected {len(expected)} bytes, got {len(actual)}")
                print(f"PASS native width {width}, case {i+1}: {len(commands)} statuses, 384000 pixels")
        print(f"PASS: {2*len(CASES)} firmware/reference comparisons")

if __name__=="__main__":
    main()
