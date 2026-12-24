from verify import config as mode, verify
from struct import pack

if mode == "byte":
    expected = ""
    for byte in [0x6e, 0x6f]:
        expected += f"checking {byte:08b}...\n"
        for variant, name in enumerate(["EVEN", "ODD"]):
            expected += f"for parity variant {name}: result: "
            expected += "data seems ok.\n" if byte.bit_count() % 2 == variant else "data is definitely wrong.\n"
else:
    expected = "The parity bit is " + ("not 0.\n" if mode == "even" else "1.\n")

records = bytearray()
answers = bytearray()
for convention in (0, 1):
    if mode == "byte":
        words = [i | upper for upper in (0, 0xffffffffffffff00) for i in range(256)]
    else:
        words = [i << shift for shift in range(0, 64, 8) for i in range(256)]
        words.extend((bit << 63) | (1 << pos) for pos in range(63) for bit in (0, 1))
    for word in words:
        records.extend(pack("<QQ", word, convention))
        if mode == "byte":
            answers.append((word & 255).bit_count() % 2 == convention)
        else:
            prediction = ((word & ((1 << 63)-1)).bit_count() % 2) ^ convention
            answers.append((prediction << 1) | (word.bit_count() % 2 == convention))
if mode == "byte":
    assert answers[0x6f] == answers[0x3f] == 1
verify(expected.encode(), records, answers)
