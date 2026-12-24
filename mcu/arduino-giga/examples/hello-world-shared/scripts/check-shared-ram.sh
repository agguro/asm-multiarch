#!/usr/bin/env bash
# Refuse to flash the shared lab if the M7 ELF allocates any D2 SRAM
# reserved for the bare-metal M4. This detects sections, not hidden
# runtime allocations; the M7 linker script must also be reviewed.
set -euo pipefail
[[ $# == 2 ]] || exit 2
dump=$("$1" -h "$2")
ranges=$(awk '
    $1 ~ /^[0-9]+$/ && NF >= 7 {
        size=$3; vma=$4; name=$2
        if (getline && /ALLOC/) print size, vma, name
    }
' <<< "$dump")
[[ -n "$ranges" ]] || { echo "No allocated M7 sections found." >&2; exit 1; }
while read -r size vma name; do
    [[ "$size" =~ ^[0-9a-fA-F]+$ && "$vma" =~ ^[0-9a-fA-F]+$ ]] || exit 1
    n=$((16#$size)); a=$((16#$vma)); e=$((a+n))
    (( n > 0 )) || continue
    if (( (a < 0x30048000 && e > 0x30044000) ||
          (a < 0x10048000 && e > 0x10044000) )); then
        printf 'M7 section %s overlaps M4 D2 RAM: 0x%x..0x%x\n' "$name" "$a" "$e" >&2
        exit 1
    fi
done <<< "$ranges"
echo "M7 ELF: no allocated sections overlap M4 D2 RAM."
