# System V semaphore peers

The [x86_64 subtree and staging examples](../../../../x86_64/examples/ipc/semaphores/README.md)
credit W. Richard Stevens, UNIX Network Programming, second edition,
volume 2, page 295. The exclusive creator increments the initial zero
once to publish sem_otime. A peer polls IPC_STAT up to ten times at
one-second intervals. Each six-byte operation has three 16-bit fields.
SEM_UNDO releases the lock on process exit.

Use `make test-all` to build both Armv8-A PIEs and run with QEMU user in
private directories. The harness uses an isolated PTY. Both modes passed
rollback, missing receipt refusal, contention, release on EOF, explicit
unlock, no-echo input, terminal restoration on termination and verified
removal. Output reads accumulate separately written prompts.

For manual use, build with `make` and copy both programs into a trusted
empty directory. Start two copies of semdemo there. Press Return to
lock and again to unlock. The set persists after exit. Run semrm there
after both peers exit and before deleting the private copies.
[ipc_key](../../../lib/ipc/README.md) derives the key from ./semdemo
and project J. Keep the key file and owner-only .semdemo.id unchanged.
Both joining and removal require the ID written by the exclusive creator.
