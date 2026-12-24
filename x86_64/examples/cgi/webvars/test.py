"""Supply the entire envp explicitly, including nonstandard raw entries."""
import ctypes
from html import escape
import os
from pathlib import Path
import sys
import tempfile

binary = Path(sys.argv[1])
table = binary.parent.name == "basics"
execve = ctypes.CDLL(None).execve
pointer = ctypes.c_char_p
argv = (pointer * 4)(b"webvars", b"ignored", b"extra", None)


def run(entries, stream, status):
    envp = (pointer * (len(entries) + 1))(*(s.encode() for s in entries), None)
    pid = os.fork()
    if not pid:
        os.dup2(stream.fileno(), 1)
        execve(bytes(binary), argv, envp)
        os._exit(127)
    assert os.waitpid(pid, 0)[1] == status << 8


for entries in [[], ["A=1", "B=two=three", "A=4"], ["EMPTY=", "bare", "", "=value"],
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
print(binary, "four synthetic envp vectors and failed output passed")
