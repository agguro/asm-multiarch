# A libnotify client

Use `make check` to build and inspect the PIE. Use `make test-all` for
isolated release and DWARF tests. A direct launch sends a notification
to the current desktop, so use the test harness instead.

The archive, review, subtree and staging copies follow a
[Stack Overflow example](https://stackoverflow.com/questions/20317417/nasm-notify-send/64191219#64191219).
The client initializes libnotify, creates a notification with no icon,
shows it and releases its GObject reference before uninitializing.
An initialization, creation or delivery failure returns status 1.

The test uses dbus-run-session with a fresh home and Xvfb. A local
Gio receiver checks the actual Notify request, maps the supplied summary
and body in a GTK 3 window, verifies visibility with xdotool and closes
it. The receiver rejects a second request to test error propagation.
This checks the client and a test renderer. Desktop-specific notification
policies, placement and timing remain outside the test.
