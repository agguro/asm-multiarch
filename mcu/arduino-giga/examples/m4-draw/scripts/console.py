#!/usr/bin/env python3
"""ASCII terminal for the M4 drawing console; no host-side rendering."""
import argparse
import serial

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--port", default="/dev/ttyACM0")
    args = parser.parse_args()
    with serial.Serial(args.port, 115200, timeout=17, write_timeout=7) as port:
        print("M4 drawing console. Ctrl-D or Ctrl-C to exit.")
        while True:
            try:
                line = input("> ")
            except EOFError:
                return
            if not line:
                continue
            try:
                data = line.encode("ascii")
            except UnicodeEncodeError:
                print("ASCII commands only.")
                continue
            port.write(data + b"\n")
            response = port.readline()
            if not response:
                print("No response; check firmware/reset before continuing.")
                return
            print(response.decode("ascii", errors="replace").rstrip())

if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        print()
