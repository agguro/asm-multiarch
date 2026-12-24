# Gregorian Easter

Use `make` and `qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/default/easter`
to print DD/MM/YYYY lines from 1583 through 3000 inclusive.

This Armv8-A Linux PIE follows nasm-archive/projects/Easter/easter.asm
and the [GNU-as versions](../../../../x86_64/examples/math/easter/README.md).
The golden number and century corrections determine the epact. The code
subtracts the solar correction despite a plus sign in the original comment.
Increment epact 24 and also 25 when the golden number exceeds 11.
Advance from the ecclesiastical full moon to the following Sunday
and move March days above 31 into April. UDIV and MSUB produce each
two-digit field.

The archive credits a [Dutch explanation](https://nl.wikipedia.org/wiki/Paas-_en_pinksterdatum)
and [historical table](https://www.astro.oma.be/nl/informatie/wetenschappelijke-inlichtingen/wanneer-het-pasen/de-paasdata-van-1583-tot-3000/).
`make test-all` passed offline against an independent Meeus/Jones/Butcher
calculation in release and DWARF under QEMU. Both checked all 1,418
Sundays, newlines and failed output.
