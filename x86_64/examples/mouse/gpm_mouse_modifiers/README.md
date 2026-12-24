# Mouse buttons with modifiers

Run `make variants` to check all 128 combinations of four modifier
bits and three buttons, movement and release filtering, stdin EOF
and truncated events with private Unix sockets. Both historical and
native layouts are tested in release and DWARF builds.

The subtree and staging source test Shift, Ctrl, left Alt, right Alt
and each button independently. The report retains that order and the
original spaces around each button. Keyboard bytes are consumed silently.
See the [coordinate client](../gpm_mouse_client/README.md) for record
sizes and socket selection. In an authorized disposable GPM console,
`build/release/native/gpm_mouse_modifiers --console` should report
combinations on press. Live console operation was not tested.
