# GIGA memory dump (M7)

Read-only diagnostic firmware for the owner's Arduino GIGA R1 WiFi,
using the Arduino Mbed GIGA 4.6.0 core. GNU as implements aligned range
validation and word copies. A small C++ sketch handles USB CDC, command
parsing and CRC32. No display, M4 firmware, option-byte changes or
bootloader modifications are needed.

## Supported ranges

| Region | Start | End (exclusive) |
| --- | --- | --- |
| Documented STM32H74xxx/75xxx bootloader system memory (AN2606) | 0x1FF00000 | 0x1FF1E800 |
| Internal Flash | 0x08000000 | 0x08200000 |

All addresses and lengths are four-byte aligned. No access to MMIO,
option bytes, external memory or RAM is supported. No read protection is
disabled; if the processor faults or the device refuses access, stop.
The full documented ROM range is 122 KiB (124928 bytes), not the entire
128 KiB address window. Reading it does not prove all bytes are code.

Reference: ST AN2606, STM32H74xxx/75xxx configuration in system memory
boot mode: https://www.st.com/resource/en/application_note/an2606-introduction-to-system-memory-boot-mode-stmicroelectronics.pdf

## Build and back up

Place this directory at `examples/memory-dump/` in asm-arduino-giga.
It uses the existing hello-world's scripts for validation and flashing.
Arduino CLI, the pinned core/toolchain, dfu-util and USB permissions must
already be present. Install pyserial on Debian/LMDE if needed:
`sudo apt install python3-serial`.

From the repository root:

```sh
make -C examples/memory-dump check
```

This does not touch the board. It builds for CM7 with the existing 50/50
partition, validates the ELF load addresses and binary against the
repository's existing partition checker. Then release BOOT0, reset the
board and double-press RESET to enter Arduino DFU (2341:0366, not
ST 0483:df11). Confirm with `dfu-util -l`; attach only the intended GIGA.

```sh
make -C examples/memory-dump backup
```

Keep the resulting M7 backup in the timestamped backups directory.
This backup replaces no firmware. Only after backup succeeds:

```sh
make -C examples/memory-dump flash-run
```

The project's existing DFU helper checks the board identity, programs
only the M7 application partition starting at 0x08040000, verifies the
written bytes, and then requests leave. This does replace your current
M7 application; the Arduino bootloader and M4 partition are untouched.
No flashing is performed by `make` or `make check`.

## Read a small section first

Close all serial monitors. Find the new CDC port with
`ls -l /dev/serial/by-id/` or `ls /dev/ttyACM*`. Substitute your actual
port for /dev/ttyACM0. Run from repository root:

```sh
TARGET=reversing/bootloader/st/stm32h747xi
mkdir -p "$TARGET/original" "$TARGET/disassembly"

python3 examples/memory-dump/scripts/dump.py \
    --device /dev/ttyACM0 --address 0x1ff09800 --length 64 \
    --output "$TARGET/original/vector-table-test.bin"

xxd -e -g4 "$TARGET/original/vector-table-test.bin"
```

The 0x1ff09800 address is a candidate vector location for this family,
not a verified entry point on this individual device. If the read fails,
stop and investigate normal documented debugger access instead. Do not
change read protection or attempt to unlock inaccessible memory.

If it succeeds, capture the whole documented region twice:

```sh
for suffix in a b; do
    python3 examples/memory-dump/scripts/dump.py \
        --device /dev/ttyACM0 --address 0x1ff00000 --length 0x1e800 \
        --output "$TARGET/original/system-memory-$suffix.bin" || break
done
cmp "$TARGET/original/system-memory-a.bin" "$TARGET/original/system-memory-b.bin"
sha256sum "$TARGET"/original/system-memory-?.bin
```

Only after both dumps match:

```sh
arm-none-eabi-objdump -D -b binary -m arm -M force-thumb \
    --adjust-vma=0x1ff00000 "$TARGET/original/system-memory-a.bin" \
    > "$TARGET/disassembly/system-memory.asm"
```

This is a linear disassembly, not a reconstruction; constants and tables
may be decoded as instructions. Keep vendor ROM dumps private until
redistribution rights are known.

## Protocol

- Host sends ASCII `PING\n`; firmware replies `GIGA-MEMDUMP/1\r\n`.
- Host sends `DUMP aaaaaaaa llllllll\n` with eight hexadecimal digits each.
- Firmware validates the complete interval before loads.
- On success it sends `OK\r\n`, exactly length binary bytes, and a
  four-byte little-endian IEEE CRC32. No extra text follows.
- Invalid requests receive an ERR line. Python checks length and CRC
  before creating a new output file and refuses to overwrite a file.
- No access fault recovery is installed: a rejected CPU read may stop
  the firmware; reset and investigate if a read times out.

## Validation

`make test` exercises host protocol, range boundaries, CRC detection and
short reads with simulated serial replies. The C++ transport passed a native syntax check with a stub Arduino header.
The ARM target and physical
GIGA have not been built or tested in the authoring environment.

## Software boot commands

The original PING and DUMP protocol is unchanged. The new commands are:

| Command (ASCII, newline terminated) | Response | Action |
| --- | --- | --- |
| CAPS | BOOT ARDUINO ST | Advertise boot commands |
| BOOT ARDUINO | OK BOOT ARDUINO | Arduino's 1200-baud reset callback, USB 2341:0366 |
| BOOT ST | OK BOOT ST | Experimental jump into ST system memory, expected USB 0483:df11 |

Arduino's reset callback uses its existing RTC backup-register marker.
BOOT ST validates the ROM vector at 0x1FF09800 before acknowledging,
disconnects USB, deinitializes clocks and interrupts, disables caches and
MPU, and hands over the stack and PC using a GNU Thumb assembly routine.
It does not drive BOOT0, change option bytes, or perform a hardware reset.
The ST ROM may depend on additional reset state; an acknowledgement alone
does not establish that it started successfully. If USB fails to enumerate,
release BOOT0 and reset once, or use physical BOOT0 + RESET for factory DFU.
The complete transition must still be validated on the physical GIGA.

After installing the new firmware, with only the intended GIGA connected:

```sh
python3 reversing/download-roms.py --stage boot-arduino
dfu-util -l
python3 reversing/download-roms.py --stage boot-st
dfu-util -l
python3 reversing/download-roms.py --stage dfu
```

The second command leaves Arduino DFU without downloading a firmware image,
waits for the CDC device on the same USB port, and sends BOOT ST.
To capture everything in one run, start from the memory-dump application:

```sh
python3 reversing/download-roms.py --device /dev/ttyACM0 --full-flash --qspi
```

Order: runtime reads, Arduino DFU/QSPI, return to runtime, ST DFU/option
bytes. Use --manual-factory if direct ST entry fails. Existing legacy
firmware can still enter Arduino DFU via the 1200-baud touch, but it does
not support software ST entry. The final state is ST DFU unless factory
capture is skipped; use a normal reset with BOOT0 released to return.
