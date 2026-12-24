# Hover and click menu

Despite the historical name, the subtree and staging programs use direct
ANSI output on an 80 by 24 terminal. The 30 by 10 box starts at column 25,
row 7. Moving over another label changes the inverse-video selection.
Pressing a choice reports it on row 23. Exit or Ctrl+D ends the session.
The first blank after the label no longer counts as part of the choice.

The [renderer](../ansi.inc) builds bounded frames, retaining the decimal
stack sentinel for cursor positions. `make variants` checks both builds
and record layouts, the frame, hover changes, all choices, label edges,
Exit, EOF and cursor restoration with private socket fixtures. See the
[coordinate reader](../gpm_mouse_client/README.md) for socket selection.
Use `build/release/native/gpm_ncurses_menu --console` only in an authorized
disposable GPM console. Live mouse interaction remains untested.
