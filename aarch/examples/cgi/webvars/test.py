"""Supply the entire envp explicitly, including nonstandard raw entries."""
from html import escape
from pathlib import Path
import subprocess
import sys
import tempfile

binary = Path(sys.argv[1])
table = binary.parent.name == "basics"


def run(entries, stream, status):
    # QEMU reorders entries and folds duplicate keys. Use the test-only
    # guest entry for multi-entry and nonstandard vectors.
    raw = len(entries) > 1 or any(not s.partition('=')[0] or '=' not in s for s in entries)
    env = dict(s.split('=', 1) for s in entries) if not raw else {}
    command = [sys.argv[2], '-L', sys.argv[3], binary.with_name('raw') if raw else binary,
               'ignored', 'extra']
    if raw:
        command.extend(['separator', *entries])
    result = subprocess.run(command, env={} if raw else env, stdout=stream, timeout=3)
    assert result.returncode == status


for entries in [[], ["DEMO=a=b"], ["A=1", "B=two=three"], ["A=1", "B=two=three", "A=4"], ["EMPTY=", "bare", "", "=value"],
                ["N<&>=<tag>&", "TEXT=café"]]:
    with tempfile.TemporaryFile() as output:
        run(entries, output, 0)
        output.seek(0)
        result = output.read().decode()
    assert result.startswith("Content-type: text/html\n\n")
    if table:
        assert "<title>Web Environment</title>" in result
        expected = ""
        for entry in entries:
            name, _, value = escape(entry, quote=False).partition("=")
            value = value or "<i>(undefined)</i>"
            expected += (f'<tr>\n<td class="name"><tt>{name}</tt></td>\n'
                         f'<td class="value"><tt><b>{value}</b></tt></td>\n</tr>\n')
        assert result.split('class="webvars">\n')[-1] == expected + "</table>\n</div>\n</body>\n</html>\n\n"
    else:
        body = "".join(escape(s, quote=False) + "</span><br /><span>" for s in entries)
        assert result == ("Content-type: text/html\n\n<html><head><title>Webvars</title>"
                          "</head><body><span>" + body + "</span></body></html>")
with open("/dev/full", "wb") as full:
    run(["A=1"], full, 1)
print(binary, "six synthetic envp vectors and failed output passed")
