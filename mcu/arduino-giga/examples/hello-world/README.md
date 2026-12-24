# Standalone display applications

The TEST=m7 profile uses the M7 display application. TEST=m4 uses an M7 boot-only application to start the independent M4 display application. Both use their own matching Mbed libraries.

From the repository root, configure the Arduino dependencies once:

```bash
./configure.sh
```

Build/check or flash/run with the appropriate target:

```bash
make -C examples/hello-world TEST=m7 check
make -C examples/hello-world TEST=m7 flash-run
make -C examples/hello-world TEST=m4 check
make -C examples/hello-world TEST=m4 flash-run
```

See the [repository README](../../README.md) for setup and the [template](../../template/README.md) for details of DFU backups and flashing. A successful build does not verify physical display behavior.
