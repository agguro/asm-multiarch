# A libnotify client on RISC-V 64

The [historical example](https://stackoverflow.com/questions/20317417/nasm-notify-send/64191219#64191219)
in nasm-archive/examples/interprocess-communication/notify/notify.asm
creates a notification without an icon. As in the [maintained client](../../../../x86_64/examples/ipc/notify/README.md),
release the GObject before shutting down libnotify. Initialization,
creation and delivery failures exit 1.

Use `make test-all` to build release and DWARF RV64GC PIEs and run
the local assembly test library under QEMU. Both passed exact application,
summary and body checks, NULL arguments, object identity, cleanup ordering
and failures at each stage. The fixture has no desktop connection.

`make CONFIG=system check` failed here for missing target libnotify.so.4
and libgobject-2.0.so.0. With those libraries and the matching loader,
`make CONFIG=system test-all` uses a private D-Bus session, Xvfb, host
Python Gio and GTK 3, and xdotool. It checks a mapped test renderer and
rejected delivery. This path remains unrun. Avoid direct system launches
as they can notify the active desktop.
