# GIGA Bluetooth LE

A dual-core GATT peripheral using the GIGA radio and Display Shield.

- M7: GNU-as application, status, message validation, sequence/ACK handling,
  framebuffer initialization, cache maintenance and M4 startup.
- M4: GNU-as framebuffer text display using the existing m4-draw rasterizer.
- ArduinoBLE 1.4.1: existing radio/transport/GATT library behind a small C++
  ABI adapter. The radio stack is not reconstructed yet.
- SRAM4 (D3): shared mailbox, M4 data and stack outside the Wi-Fi/lwIP D2 area.
  The build rejects M7 allocations overlapping this area and OpenAMP code.
- M7 hands the framebuffer to M4; the latter owns all subsequent drawing.

## Build and flash

Use the same Arduino Mbed GIGA 4.6.0 core, GIGA Display GFX dependency
and 50/50 flash split as wifi-connect. Install ArduinoBLE once:

    make deps
    make test
    make flash-run

Both images are flashed and read back by the shared DFU script.
No flash backup is performed implicitly. The explicit backup target remains.

The display shows GIGA-AS, its BLE address, ADVERTISING/CONNECTED,
the latest message and the number of processed writes. The BLE address uses
uppercase hexadecimal and scale 4 on both display orientations.

## Linux test

Install Bleak in a Python virtual environment (or use the system package).

    python3 -m venv .venv
    .venv/bin/pip install bleak
    .venv/bin/python scripts/send.py --address XX:XX:XX:XX:XX:XX --message "Hello GIGA"

Replace the address with the one displayed by your own GIGA.
Repeat with a different message. PASS requires an increment of the
application counter, after the M4 has acknowledged its render, plus exact
GATT read-back. The display must also visibly show the message and count.
ArduinoBLE re-enables advertising after disconnection.

This is a local BLE demo, without authentication or pairing requirements.
Only send non-sensitive test text. Do not expose control operations through it.

## GATT protocol

All UUIDs share the suffix `-4bf8-4a56-8b12-7b6f93b87747`.

| Prefix | Type | Meaning |
|---|---|---|
| c67b0001 | Service | GIGA text service |
| c67b0002 | Read/write | Up to 20 ASCII bytes, write with response |
| c67b0003 | Read | 32-bit little-endian completed-message counter |

One write at a time; wait for its ACK before the next write.
Nonprintable bytes display as question marks. The client rejects these.
Counter wraps modulo 2^32. GATT write response alone is not a display ACK.
The M4 mailbox ACK confirms drawing completed, not optical verification.
The M7 disables mailbox publication after a 3 s ACK timeout.

## Verification

Host tests cover input validation, ACK wrap, timeout and read-back,
and SRAM4 overlap/relocation checks. M7 and M4 sources were assembled
with LLVM's ARM assembler for syntax checking. The owner built and flashed the firmware on the GIGA and verified a BLE
write of "hello": PASS, M4 display ACK 1, 5 bytes, 316.1 ms. The subsequent
uppercase/scale-4 address display adjustment needs a visual hardware retest.
