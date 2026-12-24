#!/usr/bin/env bash
# GIGA R1 / Arduino DFU bootloader. All writes are partition-limited.
set -euo pipefail
export LC_ALL=C
DFU_UTIL=${DFU_UTIL:-dfu-util}
DFU_TIMEOUT=${DFU_TIMEOUT:-15}
BACKUPS=${BACKUPS:-backups}
PORT=${PORT:-}
SERIAL=${SERIAL:-}
RESET_AFTER_FLASH=${RESET_AFTER_FLASH:-0}
action=${1:-}; shift || true

M7_ADDR=0x08040000; M7_SIZE=786432
M4_ADDR=0x08100000; M4_SIZE=1048576
INT_ADDR=0x08000000; INT_SIZE=2097152
EXT_ADDR=0x90000000; EXT_SIZE=16777216

die() { echo "$*" >&2; exit 1; }
command -v "$DFU_UTIL" >/dev/null || die "dfu-util is missing."
[[ "$DFU_TIMEOUT" =~ ^[1-9][0-9]*$ ]] || die "DFU_TIMEOUT must be a positive integer."

[[ "$RESET_AFTER_FLASH" == 0 || "$RESET_AFTER_FLASH" == 1 ]] || die "RESET_AFTER_FLASH must be 0 or 1."

case "$action" in
    write-both|verify-both) [[ $# == 2 ]] || die "Expected M7 and M4 binaries.";;
    write-m7|write-m4|verify-m7|verify-m4) [[ $# == 1 ]] || die "Expected one binary.";;
    enter|reset|read-all|read-m7|read-m4) [[ $# == 0 ]] || die "Unexpected argument.";;
    *) die "Unknown DFU action: $action";;
esac

validate_size() {
    local file=$1 limit=$2 n
    [[ -s "$file" ]] || die "Missing or empty image: $file"
    n=$(stat -c %s "$file")
    (( n >= 8 && n <= limit )) || die "Invalid image size: $file ($n bytes)"
}
case "$action" in
    write-both|verify-both) validate_size "$1" "$M7_SIZE"; validate_size "$2" "$M4_SIZE";;
    write-m7|verify-m7) validate_size "$1" "$M7_SIZE";;
    write-m4|verify-m4) validate_size "$1" "$M4_SIZE";;
esac

# Only USB PID 0366, not STM32 ROM DFU (0483:df11).
base=("$DFU_UTIL" -d 2341:0366)
list_dfu() { "${base[@]}" -l 2>/dev/null || true; }
read_serials() {
    list_dfu | awk '/Found DFU:.*alt=0,/ {
        if (match($0,/serial="[^"]+"/)) print substr($0,RSTART+8,RLENGTH-9)
        else print "__missing_serial__"
    }' | sort -u
}
is_giga() {
    local props
    [[ -c "$1" ]] || return 1
    props=$(udevadm info -q property -n "$1" 2>/dev/null) || return 1
    grep -qx 'ID_VENDOR_ID=2341' <<< "$props" &&
    grep -qx 'ID_MODEL_ID=0266' <<< "$props"
}
runtime_ports() {
    local p
    for p in /dev/ttyACM*; do
        if is_giga "$p"; then printf '%s\n' "$p"; fi
    done
    return 0
}

choose_dfu() {
    local serial
    local -a found=()
    mapfile -t found < <(read_serials)
    if [[ -n "$SERIAL" ]]; then
        for serial in "${found[@]}"; do
            if [[ "$serial" == "$SERIAL" ]]; then selected=$serial; return 0; fi
        done
        return 1
    fi
    (( ${#found[@]} <= 1 )) || die "Multiple GIGA boards in DFU: specify SERIAL=..."
    if (( ${#found[@]} == 1 )); then
        [[ "${found[0]}" != "__missing_serial__" ]] || die "DFU device has no serial; cannot lock its identity."
        selected=${found[0]}
        return 0
    fi
    return 1
}

selected=
mapfile -t ports < <(runtime_ports)
if choose_dfu; then
    if [[ -z "$SERIAL" ]] && (( ${#ports[@]} > 0 )); then
        die "A GIGA is in DFU and another is in runtime mode. Disconnect the other board or specify SERIAL=..."
    fi
else
    [[ "$action" != reset ]] || die "No selected GIGA in DFU mode; reset does not write or enter DFU."
    if [[ -z "$PORT" ]]; then
        (( ${#ports[@]} == 1 )) || die "Expected one GIGA runtime port. Set PORT=... or double-press RST and retry."
        PORT=${ports[0]}
    fi
    is_giga "$PORT" || die "$PORT is not a confirmed GIGA runtime port."
    echo "Requesting Arduino DFU on $PORT (1200 bps)..."
    # Bash-only serial touch. A bare-metal application has no USB CDC.
    timeout 5s stty -F "$PORT" 1200 cs8 -parenb -cstopb clocal hupcl ||
        echo "Serial touch did not complete; waiting for DFU..." >&2
    for ((i=0;i<DFU_TIMEOUT*4;i++)); do
        if choose_dfu; then break; fi
        sleep 0.25
    done
    [[ -n "$selected" ]] || die "DFU timeout. Double-press RST (not BOOT0) and retry."
fi
dfu=("${base[@]}" -S "$selected")
echo "GIGA DFU serial: $selected"
# Same serial is used for every operation in this invocation.

read_region() {
    local alt=$1 addr=$2 size=$3 target=$4
    echo "Reading $target ($size bytes)..."
    if "${dfu[@]}" -a "$alt" -s "$addr:$size" -U "$target.partial" &&
       [[ -f "$target.partial" ]] &&
       [[ "$(stat -c %s "$target.partial")" == "$size" ]]; then
        mv -- "$target.partial" "$target"
    else
        echo "Incomplete or unavailable: $target" >&2
        return 1
    fi
}
write_region() {
    local addr=$1 image=$2
    "${dfu[@]}" -a 0 -s "$addr" -D "$image"
}
verify_region() {
    local addr=$1 image=$2 temp=$3
    read_region 0 "$addr" "$(stat -c %s "$image")" "$temp"
    cmp "$image" "$temp"
    echo "Verified: $image"
}
new_backup() {
    mkdir -p -- "$BACKUPS"
    dir=$(mktemp -d "$BACKUPS/$(date +%Y%m%d-%H%M%S)-XXXXXXXX")
    "${dfu[@]}" -l > "$dir/dfu-interfaces.txt"
    echo "Backup: $dir"
}
finish_backup() {
    if compgen -G "$dir/*.bin" >/dev/null; then
        (cd "$dir" && sha256sum -- *.bin > SHA256SUMS)
    fi
    echo "Backup: $dir. Press RST once to restart."
}

leave_dfu() {
    echo "Requesting DFU leave at $M7_ADDR; no flash write..."
    "${dfu[@]}" -a 0 -s "$M7_ADDR:leave"
    echo "DFU leave request completed."
}
finish_write() {
    if [[ "$RESET_AFTER_FLASH" == 1 ]]; then
        leave_dfu
    else
        echo "Verification complete. Run make reset or press RST once."
    fi
}

case "$action" in
    enter) "${dfu[@]}" -l;;
    reset) leave_dfu;;
    write-both)
        # Write M4 before M7. Verify both while still in the bootloader.
        write_region "$M4_ADDR" "$2"
        write_region "$M7_ADDR" "$1"
        temp=$(mktemp -d); trap 'rm -rf -- "$temp"' EXIT
        verify_region "$M4_ADDR" "$2" "$temp/m4.bin"
        verify_region "$M7_ADDR" "$1" "$temp/m7.bin"
        echo "Both images verified."
        finish_write
        ;;
    write-m7)
        write_region "$M7_ADDR" "$1"
        temp=$(mktemp -d); trap 'rm -rf -- "$temp"' EXIT
        verify_region "$M7_ADDR" "$1" "$temp/m7.bin"
        echo "M7 verified; existing M4 firmware is unchanged."
        finish_write
        ;;
    write-m4)
        write_region "$M4_ADDR" "$1"
        temp=$(mktemp -d); trap 'rm -rf -- "$temp"' EXIT
        verify_region "$M4_ADDR" "$1" "$temp/m4.bin"
        echo "M4 verified."
        finish_write
        ;;
    read-all)
        new_backup
        status=0
        if read_region 0 "$INT_ADDR" "$INT_SIZE" "$dir/internal-flash.bin"; then
            dd if="$dir/internal-flash.bin" of="$dir/boot-reserved.bin" bs=131072 count=2 status=none
            dd if="$dir/internal-flash.bin" of="$dir/m7.bin" bs=131072 skip=2 count=6 status=none
            dd if="$dir/internal-flash.bin" of="$dir/m4.bin" bs=131072 skip=8 count=8 status=none
        else
            status=1
            read_region 0 "$INT_ADDR" 262144 "$dir/boot-reserved.bin" || true
            read_region 0 "$M7_ADDR" "$M7_SIZE" "$dir/m7.bin" || true
            read_region 0 "$M4_ADDR" "$M4_SIZE" "$dir/m4.bin" || true
        fi
        read_region 1 "$EXT_ADDR" "$EXT_SIZE" "$dir/external-flash.bin" || status=1
        finish_backup
        exit "$status"
        ;;
    read-m7|read-m4)
        new_backup
        status=0
        if [[ "$action" == read-m7 ]]; then
            read_region 0 "$M7_ADDR" "$M7_SIZE" "$dir/m7.bin" || status=1
        else
            read_region 0 "$M4_ADDR" "$M4_SIZE" "$dir/m4.bin" || status=1
        fi
        finish_backup
        exit "$status"
        ;;
    verify-both|verify-m7|verify-m4)
        temp=$(mktemp -d); trap 'rm -rf -- "$temp"' EXIT
        case "$action" in
            verify-both)
                verify_region "$M7_ADDR" "$1" "$temp/m7.bin"
                verify_region "$M4_ADDR" "$2" "$temp/m4.bin";;
            verify-m7) verify_region "$M7_ADDR" "$1" "$temp/m7.bin";;
            verify-m4) verify_region "$M4_ADDR" "$1" "$temp/m4.bin";;
        esac
        echo "Press RST once to restart."
        ;;
esac
