"""Compare complete output with Gregorian UTC dates and independent sine values."""
from datetime import date, datetime, timedelta, timezone
import math
import os
from pathlib import Path
import subprocess
import sys
import tempfile

binary = Path(sys.argv[1]).resolve()


def today():
    return datetime.now(timezone.utc).date()


def expected(days):
    output = "--- Biorhythm Status for Today ---\n"
    for label, period in [("Physical Energy:", 23), ("Emotional Mood:", 28),
                          ("Intellectual:", 33)]:
        angle = math.tau * (days % period) / period
        output += f"{label:17}{round(100 * math.sin(angle))}%\n"
    return output.encode()


def run(*args):
    return subprocess.run([sys.argv[2], "-L", sys.argv[3], binary, *args], env={}, capture_output=True, timeout=3)


with tempfile.TemporaryDirectory() as work:
    os.chdir(work)
    fixtures = [date.min, date(1600, 2, 29), date(1900, 3, 1),
                date(1969, 12, 31), date(1970, 1, 1), date(2000, 2, 29)]
    fixtures.extend(date(2001, month, 1) for month in range(1, 13))
    fixtures.extend(today() - timedelta(days=i) for i in range(34))
    for birth in fixtures:
        before = today()
        result = run(birth.isoformat().replace("-", ""))
        after = today()
        assert result.returncode == 0 and not result.stderr, (birth, result)
        assert result.stdout in [expected((day - birth).days) for day in (before, after)], (birth, result)
    for value in ("", "2000010", "200001011", "2000010x", "20/00101", "00000101",
                  "20000001", "20001301", "20000100", "20000431", "19000229",
                  "20010229", "20000230", "99991231"):
        result = run(value)
        assert result.returncode == 1 and not result.stdout
        assert result.stderr == b"Error: Invalid date format. Use YYYYMMDD.\n"
    for args in ([], ["20000101", "extra"]):
        result = run(*args)
        assert result.returncode == 1 and not result.stderr
        assert result.stdout == b"Usage: ./biorhythm YYYYMMDD\n"
    with open(os.devnull, "rb") as readonly:
        assert subprocess.run([sys.argv[2], "-L", sys.argv[3], binary, "20000101"], env={}, stdout=readonly,
                              timeout=3).returncode == 1
print(binary, "52 valid dates, 14 invalid, two usage and failed output passed")
