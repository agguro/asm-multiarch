"""Cross-check every line with the Meeus/Jones/Butcher calculation."""
import datetime
import subprocess
import sys


def expected(year):
    a = year % 19
    b, c = divmod(year, 100)
    d, e = divmod(b, 4)
    f = (b + 8) // 25
    g = (b - f + 1) // 3
    h = (19 * a + b - d - g + 15) % 30
    i, k = divmod(c, 4)
    l = (32 + 2 * e + 2 * i - h - k) % 7
    m = (a + 11 * h + 22 * l) // 451
    month, offset = divmod(h + l - 7 * m + 114, 31)
    day = datetime.date(year, month, offset + 1)
    assert day.weekday() == 6
    return day.strftime("%d/%m/%Y\n")


binary = [sys.argv[2], "-L", sys.argv[3], sys.argv[1]]
result = subprocess.run(binary, env={}, check=True, capture_output=True, timeout=2)
assert not result.stderr
assert result.stdout == "".join(map(expected, range(1583, 3001))).encode()
with open("/dev/full", "wb") as full:
    assert subprocess.run(binary, env={}, stdout=full, timeout=2).returncode == 1
print(binary, "1418 Sundays and output failure passed")
