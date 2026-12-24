# Four regions of interest

The subtree and staging programs use a column-major grid of 38 by 10
windows at columns 1 and 40, rows 1 and 12. Each region includes its
border. Crossing the gap leaves a region. Press and release messages
appear near the bottom, with button priority left, middle, right.
The shared ANSI renderer emits full rows into a frame buffer instead of
writing 38 bytes into the original 21-byte blank status string.

`make variants` compares the entire synthetic display stream for both
record sizes and builds, including all regions, borders, gaps, combined
buttons, release, Ctrl+D and cursor restoration. See the [coordinate
example](../gpm_mouse_client/README.md) for private socket details.
In an authorized disposable GPM console with at least 80 by 24 cells,
`qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/native/gpm_roi_windows --console` should track crossings
and clicks until Ctrl+D. No live console was tested.

The [x86 fixtures](../../../../x86_64/examples/mouse/gpm_roi_windows/README.md) passed under
QEMU for all four builds. The native configuration name refers to
the 28-byte record format. Only synthetic events were used.
