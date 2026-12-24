#!/usr/bin/env bash
# Validate all loadable contents and the raw binary before DFU writes.
set -euo pipefail
[[ $# == 5 ]] || exit 2
objdump=$1 objcopy=$2 core=$3 elf=$4 bin=$5
case "$core" in
    m7) start=$((0x08040000)); end=$((0x08100000));;
    m4) start=$((0x08100000)); end=$((0x08200000));;
    *) exit 2;;
esac
[[ -s "$elf" && -s "$bin" ]] || { echo "Missing or empty image: $core" >&2; exit 1; }

dump=$("$objdump" -h "$elf")
# GNU objdump prints section flags on the line after size/VMA/LMA.
ranges=$(awk '
    $1 ~ /^[0-9]+$/ && NF >= 7 {
        size=$3; lma=$5; name=$2
        if (getline && /CONTENTS/ && /ALLOC/ && /LOAD/)
            print size, lma, name
    }
' <<< "$dump")
[[ -n "$ranges" ]] || { echo "No loadable sections in $elf" >&2; exit 1; }
lowest=$end
highest=$start
while read -r size lma name; do
    [[ "$size" =~ ^[0-9a-fA-F]+$ && "$lma" =~ ^[0-9a-fA-F]+$ ]] || exit 1
    n=$((16#$size)); a=$((16#$lma))
    (( n > 0 )) || continue
    if (( a < start || a+n > end )); then
        printf 'Unsafe ELF load section %s: 0x%x..0x%x\n' "$name" "$a" "$((a+n))" >&2
        exit 1
    fi
    if (( a < lowest )); then lowest=$a; fi
    if (( a+n > highest )); then highest=$((a+n)); fi
done <<< "$ranges"
bytes=$(stat -c %s "$bin")
if (( lowest != start || bytes != highest-start || bytes < 8 || bytes > end-start )); then
    echo "$core: unsafe flash base or binary extent" >&2; exit 1
fi

# Confirm binary is exactly the raw image from this ELF.
temp=$(mktemp)
trap 'rm -f -- "$temp"' EXIT
"$objcopy" -O binary "$elf" "$temp"
cmp "$bin" "$temp"

# First two words: little-endian initial stack and Thumb reset PC.
read -r b0 b1 b2 b3 b4 b5 b6 b7 < <(od -An -tx1 -N8 "$bin")
sp=$((16#$b3$b2$b1$b0)); pc=$((16#$b7$b6$b5$b4))
if (( sp == 0 || sp == 0xffffffff || sp%8 != 0 || (pc&1)==0 || (pc&~1)<start || (pc&~1)>=start+bytes )); then
    echo "$core: invalid initial SP or reset vector" >&2; exit 1
fi
printf '%s: %d / %d bytes; flash 0x%08x; SP=0x%08x; reset=0x%08x\n' "$core" "$bytes" "$((end-start))" "$start" "$sp" "$pc"
