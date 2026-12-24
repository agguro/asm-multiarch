# A parent sends text to a child

Use `make` and `build/release/archive/pipedemo3` for the archive's plain
40-byte chunks. Use `make CONFIG=counted` and `build/release/counted/pipedemo3`
for the subtree's eight-byte reads with counts and a receipt on each row.
Both retain the original paragraph and final spacing.

The child reads up to its selected width and places the suffix immediately
after the actual data. This fixes the archive, review and staging mismatch
between a 20-byte buffer and a 40-byte request. The parent closes the
writer and checks the child's wait status before announcing completion.
Direct writes need no stdio flush. The original fsync on stdout was
unsuitable for pipes and terminals.

`make variants` checks both layouts in release and DWARF builds including
the shorter last row, descriptor exhaustion and child output failure.
Use `make CONFIG=counted MODE=debug callgrind` for per-process profiles.
