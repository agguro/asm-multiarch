# A browser command as execve data

`make` builds a launcher and an assembly probe. Inspect the two NUL-delimited
arguments with `build/release/archive/exeapp4 | od -c`. The original target
was /usr/bin/firefox. This exercise runs only the sibling browser-probe
and never connects to a display or network. The original programs remain
available as historical references.

The archive, review and staging pass the linuxnasm address. `CONFIG=subtree`
selects the agguro address. Both retain the combined firefox -new-tab
string as argv[0]. execve passes that string intact, so the option is not a
separate argument. The child checks that DISPLAY=:0 and PATH=/usr/bin
are the only environment entries before reporting argv. The historical
comments cite [this execve example](http://geoffgarside.co.uk/2009/08/28/using-execve-for-the-first-time/).

`make variants` checks both layouts in release and DWARF builds including
missing companions and rejected environments. `make MODE=debug callgrind`
profiles the launcher. Actual browser behavior remains untested.
