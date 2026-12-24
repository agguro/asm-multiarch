# GIGA Wi-Fi station

Connect the GIGA R1's supplied antenna and use a 2.4 GHz WPA/WPA2-Personal
network with DHCP. The display shows the configured network name, connection
state, IPv4 address, RSSI in dBm, number of attempts and the raw Arduino
WiFi status code. No network server or cloud service is started.

## Build and flash

Requires Arduino CLI, Arduino Mbed GIGA 4.6.0 core, Arduino GigaDisplay GFX,
the ARM GNU toolchain and dfu-util, as in the other dual-core examples.

    make configure
    make test
    make check
    make backup
    make flash-run

Enter the SSID and WPA/WPA2 password when prompted. The password is not
echoed, and the local header (mode 0600) is normally stored at
`~/.config/asm-arduino-giga/wifi-config.h`. Run `make configure` again to
change networks. A different local path may be selected with WIFI_CONFIG.

**The password is compiled into the M7 firmware. Keep the generated
build directory, flash backups and firmware images private.** This example
ignores build, backups and local config in Git; do not force-add them.
The password is not sent to the M4 or shown on the display. The store is
not encrypted.

Both cores are replaced, as in usb-mouse-display. The DFU script checks
the installed flash image and the build checks the 50/50 flash partition
and shared RAM. Press RST once if the previous program remains on screen.

## Architecture

- M7 initializes the display, hands framebuffer ownership to M4, and runs
  the Arduino WiFi library. A small C++ ABI bridge exposes begin/status,
  IPv4 address and RSSI.
- M7 GNU-as implements polling (1 s), connection retry (15 s after a
  previous attempt or last connected sample), cache maintenance and
  sequence-numbered status messages with acknowledgements.
- M4 GNU-as formats IPv4, unsigned counters and signed RSSI, and renders
  on the 800 x 480 logical display using the existing m4-draw primitives.
  Only changed snapshots are sent. Static labels are not erased.
- The SSID is capped at 32 bytes and non-printable/non-ASCII bytes are
  shown as question marks; the original SSID is used for connection.
- WiFi's linked .lwip_sec occupies D2 SRAM through 0x30047e93 on the
  owner's build, so this example places the mailbox and M4 workspace
  in SRAM4 (D3), 0x38000000–0x38003fff. The rasterizer's include is
  relocated during the build. M7 ELF allocations in that range and
  linked OpenAMP/RPMsg code are rejected; the M4 stack is checked.
  Do not combine this layout with Arduino RPC/OpenAMP, whose linker
  reserves other SRAM4 addresses.
- No raw WiFi stack rewrite is attempted yet.

## Hardware checks

1. CONNECTING should appear while the radio joins the network.
2. CONNECTED should show a nonzero IPv4 address and RSSI.
3. Ping the displayed address from a computer on the same local network.
   ICMP can be blocked by the network; a failed ping alone is inconclusive.
4. Switch the access point off and back on to check reconnection.
   DISCONNECTED - RETRY or WAITING FOR IP may appear temporarily.
5. The Arduino raw status code assists diagnosis.

If the screen stays on CONNECTING, the Arduino radio stack may be blocked
or the QSPI WiFi firmware may be missing. Check USB serial output at
115200 baud. Arduino Mbed GIGA 4.6.0's WiFi code can stop with a firmware
filesystem error; its official WiFiFirmwareUpdater sketch may be required.
Do not run a QSPI updater automatically; preserve existing QSPI content and
follow the official instructions before deciding to update.

See [Arduino GIGA R1 user manual](https://docs.arduino.cc/tutorials/giga-r1-wifi/cheat-sheet/)
and the [Arduino Mbed 4.6.0 WiFi source](https://github.com/arduino/ArduinoCore-mbed/blob/4.6.0/libraries/WiFi/src/WiFi.cpp).

## Verification

Seven host tests pass, including the actual C++ bridge against a mocked
Arduino WiFi API, credentials escaping/permissions, wrap-safe retry and
decimal/IP formatting models. New M4 and M7 assembly syntax was checked
with LLVM's ARM assembler. Full GNU assembly, Arduino linking (including
the M7 flash size and WiFi runtime), radio firmware and hardware testing
are pending for the relocated version. The original owner build assembled
and linked both cores (M7 291716 bytes; M4 4688 bytes) but was correctly
blocked before flashing by the D2 overlap check. No WiFi network was contacted by these tests.
