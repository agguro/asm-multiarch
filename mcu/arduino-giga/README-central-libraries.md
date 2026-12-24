# Central GIGA libraries

Run the complete setup once from the repository root:

    ./configure.sh

To import an already generated catalog only:

    ./configure.sh --import-only --display-only

Use --all-profiles to also retain all PASS profiles under
lib/<core>/profiles/. Both cores have separate object lists, archives,
linker scripts and flags. No files are uploaded to hardware by the importer.

    make -C examples/hello-world TEST=m7 check
    make -C examples/hello-world TEST=m4 check
    make -C examples/hello-world-shared check
    make -C examples/hello-world-layers check

The first project uses Mbed on the selected runtime cores; the other two
use Mbed on M7 and bare-metal M4. Set GIGA_LIBDIR=/absolute/path/lib to
override the location. The catalog and imported binaries are local and
ignored by Git. Each example's config.mk is versioned.

The copied template is bare-metal unless config.mk is installed. Its
optional M7 runtime profile resolves the central lib/ from template/
or examples/<name>/; set GIGA_LIBDIR explicitly when working elsewhere.

Keep the ArduinoCore-mbed and library versions matching the 4.6.0 catalog.
A successful make check verifies the link and image layout, not the physical
display. No firmware is flashed during configuration.
