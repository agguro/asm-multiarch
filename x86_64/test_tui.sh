#!/bin/sh
# Use each maintained program's own fixtures, PTYs and deadlines.
set -eu
cd "$(dirname "$0")"
exec python3 -BE tools/validate.py test --tui
