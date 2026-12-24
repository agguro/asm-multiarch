# System V semaphore and removal utility

Run `make test-all` for bounded release and DWARF tests. For manual use
copy both built executables into one empty private directory and run
`./semdemo` there twice from separate terminals. Return acquires the lock
and a second Return releases it. A waiting peer proceeds when the current
holder releases or exits. After both finish, run `./semrm` from that same
directory before deleting the private copies. The set persists across runs.

The subtree and staging initsem routines were empty. The embedded C notes
credit W. Richard Stevens, UNIX Network Programming, second edition, volume
2, page 295. The assembly implements that initialization protocol for one
semaphore. The exclusive creator increments the initial zero once, setting
sem_otime. A peer checks IPC_STAT up to ten times at one-second intervals.
Each operation structure uses three 16-bit fields. SEM_UNDO balances a
lock left held by an exiting process.

The shared [key routine](../../../lib/ipc/ipc_key.s) uses ./semdemo and
project J. Only a creator writes .semdemo.id, using exclusive creation.
Both joining and removal require the same ID. The owner-only receipt and
permissions avoid acting on a set from an accidental key collision in
another directory. Use a trusted directory and keep the key file unchanged.

The tests cover failed initialization rollback, missing receipt refusal,
blocking, normal and automatic release, no-echo terminal input, restoration
on termination, removal and a final absence check against the test key.
