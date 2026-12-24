"""Expected form markup shared by the GET and POST tests."""
from html import escape


def table(query):
    rows = []
    for pair in query.split("&"):
        cells = pair.split("=", 1)
        rows.append('</td><td class="value">'.join(escape(s, quote=False) for s in cells))
    return ('<table align="left" width="25%" border="0" cellpadding="0" cellspacing="0" class="params">'
            '<tr><td><b><u>name</u></b></td><td><b><u>value</u></b></td></tr><tr><td class="name">'
            + '</td></tr><tr><td class="name">'.join(rows) + '</td></tr></table>')
