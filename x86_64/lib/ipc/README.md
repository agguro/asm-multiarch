# Linux process helpers

Use `make test-all` to build ipc.a and ipc.so for release and debug and
run a disposable process and metadata probe. These functions use direct
Linux AMD64 syscalls or integer instructions with no external library.
See each source header for clobbers and attribution.

* [decimal_line](decimal_line.s) appends an unsigned 32-bit value in RAX
  and LF to RSI plus RDX, updating the length in RDX. Reserve 21 bytes.
* [install_signal](install_signal.s) takes the signal in EDI, handler in
  RSI and flags in EDX. It supplies its own rt_sigreturn restorer. RAX
  is zero or a negative Linux error. Keep the code mapped while installed.
* [wait_child](wait_child.s) reaps the PID selected by RDI, retrying
  EINTR. RAX returns the child PID or a negative error. EDX is the raw
  wait status on success.
* [ipc_key](ipc_key.s) takes a terminated path in RDI and a nonzero
  project byte in SIL. RAX is the zero-extended key or a negative error.
  This O_PATH variant uses the low device and inode bits. Collisions
  are possible. The metadata test creates no IPC objects.
