#!/usr/bin/env python3
"""Write a local-only, permission-restricted Wi-Fi build configuration."""
import argparse
import getpass
import os
from pathlib import Path
import tempfile


def header(ssid, password):
    network = ssid.encode("utf-8")
    secret = password.encode("utf-8")
    if not 1 <= len(network) <= 32 or b"\0" in network:
        raise ValueError("SSID must have 1–32 bytes and no NUL")
    if not 8 <= len(secret) <= 63 or any(c < 32 or c > 126 for c in secret):
        raise ValueError("Use a WPA/WPA2 passphrase of 8–63 printable ASCII characters")
    def literal(value):
        return '"' + ''.join(f'\\x{b:02x}' for b in value) + '"'
    # Core 4.6.0 copies 33 bytes from the supplied SSID, even when shorter.
    return ("#pragma once\n"
            f"static const char wifi_ssid_config[33] = {literal(network)};\n"
            f"static const char wifi_pass_config[64] = {literal(secret)};\n")


def write_config(path, content):
    path = Path(path).expanduser()
    path.parent.mkdir(mode=0o700, parents=True, exist_ok=True)
    fd, temp = tempfile.mkstemp(prefix=".wifi-", dir=path.parent)
    try:
        with os.fdopen(fd, "w") as f:
            f.write(content)
        os.replace(temp, path)
    finally:
        if os.path.exists(temp):
            os.unlink(temp)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("path", type=Path)
    args = parser.parse_args()
    ssid = input("Wi-Fi SSID: ")
    password = getpass.getpass("WPA/WPA2 password: ")
    try:
        content = header(ssid, password)
    except ValueError as exc:
        parser.error(str(exc))
    write_config(args.path, content)
    print("Local Wi-Fi configuration saved:", args.path)


if __name__ == "__main__":
    main()
