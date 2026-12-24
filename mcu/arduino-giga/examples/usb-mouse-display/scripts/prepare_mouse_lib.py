#!/usr/bin/env python3
"""Stage a private USBHostGiga copy with a HID FIFO dispatch correction."""
import argparse
from pathlib import Path
import re
import shutil
import subprocess

REVISION = "67f538de2a53f89199474b1f15ac9811a40f2d0e"
CALLBACK = re.compile(
    r'(extern "C" void USBH_HID_EventCallback\(USBH_HandleTypeDef \*phost\) \{).*?^\}',
    re.M | re.S,
)

def patch_callback(source):
    def replace(match):
        if ("USBH_HID_GetKeybdInfo(phost)" not in match[0] or
                "USBH_HID_GetMouseInfo(phost)" not in match[0]):
            raise ValueError("Unexpected USBHostGiga callback")
        return match[1] + """
    // One report FIFO, one decoder selected by the active HID protocol.
    const auto type = USBH_HID_GetDeviceType(phost);
    if (type == HID_MOUSE) {
        auto event = USBH_HID_GetMouseInfo(phost);
        if (event != NULL) Mouse::rxBuffer.store_elem(*event);
    } else if (type == HID_KEYBOARD) {
        auto event = USBH_HID_GetKeybdInfo(phost);
        if (event != NULL) Keyboard::rxBuffer.store_elem(*event);
    }
}"""
    result, count = CALLBACK.subn(replace, source)
    if count != 1:
        raise ValueError("Expected exactly one pinned HID callback")
    return result

def patch_wheel(header, decoder):
    """Expose the fourth byte of conventional ID-less mouse reports."""
    field = "uint8_t              buttons[3];"
    init = "mouse_info.buttons[2] = 0U;"
    marker = "    /*Decode report */"
    for content, token in ((header, field), (decoder, init), (decoder, marker)):
        if content.count(token) != 1:
            raise ValueError("Unexpected pinned mouse decoder layout")
    header = header.replace(field, field + "\n  int8_t               wheel;")
    decoder = decoder.replace(init, init + "\n  mouse_info.wheel = 0;")
    # The FIFO uses endpoint length, not actual transfer length. Short
    # packets must never reuse the previous wheel byte.
    decoder = decoder.replace(marker, marker + """
    mouse_info.wheel = 0;
    if (HID_Handle->length >= 4U &&
        USBH_LL_GetLastXferSize(phost, HID_Handle->InPipe) >= 4U)
    {
      mouse_info.wheel = (int8_t)((uint8_t *)(void *)mouse_report_data)[3];
    }""")
    return header, decoder


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("destination", type=Path)
    args = parser.parse_args()
    source, dest = args.source.resolve(), args.destination.resolve()
    if source == dest or source in dest.parents or dest in source.parents:
        parser.error("Use a separate staging directory")
    actual = subprocess.check_output(["git", "-C", str(source), "rev-parse", "HEAD"], text=True).strip()
    if actual != REVISION:
        parser.error("Wrong USBHostGiga revision")
    patched = patch_callback((source / "USBHostGiga.cpp").read_text())
    header, decoder = patch_wheel((source / "usbh_hid_mouse.h").read_text(),
                                  (source / "usbh_hid_mouse.c").read_text())
    shutil.copytree(source, dest, dirs_exist_ok=True, ignore=shutil.ignore_patterns(".git"))
    (dest / "USBHostGiga.cpp").write_text(patched)
    (dest / "usbh_hid_mouse.h").write_text(header)
    (dest / "usbh_hid_mouse.c").write_text(decoder)
    print("Staged USBHostGiga HID dispatch and wheel support:", dest)

if __name__ == "__main__":
    main()
