# Dual-core shared framebuffer

M7 initializes the display and SDRAM, then publishes a framebuffer descriptor in reserved D2 SRAM. Both cores render to one RGB565 framebuffer. M4 uses a bare-metal runtime.

From the repository root, configure the Arduino dependencies once:

```bash
./configure.sh
```

Build/check or flash/run with the appropriate target:

```bash
make -C examples/hello-world-shared check
make -C examples/hello-world-shared flash-run
```

See the [repository README](../../README.md) for setup and the [template](../../template/README.md) for details of DFU backups and flashing. A successful build does not verify physical display behavior.
