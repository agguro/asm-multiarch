"""Use synthetic octets and compare each guarded buffer separately."""
import struct
import subprocess
import sys
import tempfile

qemu, sysroot, binary = sys.argv[1:]
records = []
for position in range(6):
    for value in range(256):
        octets = bytearray(range(6))
        octets[position] = value
        records.append((octets.hex(':').encode(), octets[::-1]))
source = records[-1][0]
for bad in (b'', source[:-1], source+b'A', source.replace(b':', b'-'), b'G'+source[1:]):
    records.append((bad, None))

with tempfile.TemporaryFile() as stream:
    for text, _ in records:
        stream.write(text.ljust(20, bytes(1)) + b'!'*28)
    stream.seek(0)
    output = subprocess.check_output([qemu, '-L', sysroot, binary], stdin=stream, timeout=5)
for (text, octets), (status, raw, display) in zip(records, struct.iter_unpack('<i8s20s', output), strict=True):
    if octets is None:
        if status != -1 or raw[::7] != b'!!' or display != b'!'*20:
            sys.exit('invalid text mishandled')
    elif status or raw != b'!' + octets + b'!' or display != b'!' + text.upper() + bytes(1) + b'!':
        sys.exit('address round trip failed')
print(len(records), 'guarded address cases passed')
