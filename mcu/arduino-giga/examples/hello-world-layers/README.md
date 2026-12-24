# Independent dual-core LTDC layers

M7 initializes the display and SDRAM; M7 and bare-metal M4 render into different RGB565 framebuffers and the LTDC combines the layers in hardware. See [the layer implementation notes](README-layers.md).

From the repository root, configure the Arduino dependencies once:

```bash
./configure.sh
```

Build/check or flash/run with the appropriate target:

```bash
make -C examples/hello-world-layers check
make -C examples/hello-world-layers flash-run
```

See the [repository README](../../README.md) for setup and the [template](../../template/README.md) for details of DFU backups and flashing. A successful build does not verify physical display behavior.
