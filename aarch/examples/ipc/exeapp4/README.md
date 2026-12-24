# exeapp4 on AArch64

Inspect browser arguments offline using a local assembly probe.

The archive selection preserves the linuxnasm address from
nasm-archive/examples/interprocess-communication/exeapp4.asm. CONFIG=subtree
uses the agguro address. Both retain the combined firefox -new-tab argv[0].
Only the sibling browser-probe runs. It prints two NUL-delimited arguments
after validating the two environment entries. No display, browser or
network is accessed. Actual browser behaviour remains untested.

The strace test requires DISPLAY=:0 then PATH=/usr/bin at execve. QEMU
user mode reversed the order on entry to the probe in local tests, so
the probe accepts either order while rejecting missing, extra or changed
values. Cross hosts need binfmt support for the self-contained child PIE.
A missing child returns 127.

See [the maintained x86_64 example](../../../../x86_64/examples/ipc/exeapp4/README.md)
for source history. Run `make variants` with cross binutils and QEMU
for release and DWARF Armv8-A Linux PIEs. Outputs are under
build/<mode>/<configuration>. Native Callgrind was not run.
