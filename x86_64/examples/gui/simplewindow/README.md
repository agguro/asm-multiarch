# A simple window

Leave the size and position to GTK.

The [GTK entry macros](../../../include/macros/gtk_window.inc) provide
writable argc and argv slots for gtk_init_check while preserving SysV
stack alignment. The window title is “A simple window”. Closing the
window emits destroy, which quits the GTK main loop. The process exits
0 after a normal close and 1 if GTK cannot initialize.

## Build and test

On Linux AMD64 use GNU make and binutils with GTK 3, GObject and libc.

```sh
make
xvfb-run -a ./build/release/simplewindow
make BUILD_MODE=debug
make -j4 test-all
```

The standalone Xvfb invocation waits for a close event. Use test-all
for automated interaction. Debug produces DWARF and a listing. Release
is stripped. Both BUILD_MODE and MODE select the build.

Native tests passed in both modes. The [Python helper](../../../tests/gui/window.py)
checks startup failure without a display and launches a private Xvfb
session with a disposable home. It uses xauth, xdotool and libX11 to
identify the visible title for the child PID, send WM_DELETE_WINDOW,
and check for clean exit with empty application logs.

## History

Roberto Aguas Guerreiro [agguro] supplied the original
`x86_64/examples/gui/gtk3/simplewindow/simplewindow.asm` and local Makefile.
The PIE port in `x86_64_consolidated/gui/simplewindow/simplewindow.s`
preserves the GTK startup arguments. This version uses gtk_init_check
so failure without a display returns a testable status.
