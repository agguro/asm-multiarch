"""Calendar reference checks; optional comparison with an isolated NASM build."""
import calendar
import ctypes as c
from pathlib import Path
import sys

module = c.CDLL(str(Path(sys.argv[1]).resolve()))
legacy = 'legacy' in sys.argv
count = 0


def check(name, value, expected):
    global count
    fn = getattr(module, name)
    fn.argtypes = [c.c_uint64]
    fn.restype = c.c_uint64
    result = fn(value)
    if result != expected:
        raise AssertionError((name, value, expected, result))
    count += 1


for month in range(1, 13):
    length = calendar.monthrange(2023, month)[1]
    check('daysinmonth', month, length)
    check('trimester', month, (month-1)//3 + 1)
    check('quadrimester', month, (month-1)//4 + 1)
    check('semester', month, (month-1)//6 + 1)
    check('shiftedmonth', month, (month-3) % 12 + 1)
    if not legacy:
        check('daysinmonth_legacy', month, length)
        check('easter_shifted_month', month, (month-3) % 12 + 1)
if not legacy:
    for day in range(1, 8):
        check('is_weekend', day, day in (6, 7))

years = [0, 100, 400, 1900, 2000, 2012, 2024, 2100, 2400]
if 'smoke' not in sys.argv:
    years = [*range(10000), 2**32, 2**63, 2**64 - 16, 2**64 - 1]
for year in years:
    expected = calendar.isleap(year)
    check('leapyear', year, expected)
    if not legacy:
        check('is_leapyear', year, expected)
        check('is_leapyear_bin', year, expected)
        if year < 10000:
            packed = int(str(year), 16)
            check('is_leapyear_packedbcd', packed, expected)
            check('is_leapyear_packedbcd_horner', packed, expected)
print(sys.argv[1], count, 'passed')
