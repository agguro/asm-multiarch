# Gregorian Easter

Run `make` and `build/release/easter` to print one DD/MM/YYYY line per
year from 1583 through 3000 inclusive. `make debug` keeps DWARF symbols.
`make test-all` checks both binaries against an independent Meeus/Jones/Butcher
calculation, including every newline, and checks failed output on /dev/full.

The archive's Easter project and both GNU-as checkpoints use a golden number
and century corrections to calculate the epact. The code subtracts the solar
correction X, despite the plus sign in the original comment. Adjust epact 24
and also 25 when the golden number exceeds 11. Count forward from the
ecclesiastical full moon to the next Sunday and roll March days above 31
into April. The local pair routine converts two decimal digits with DIV.

The original comments credit [the Dutch explanation](https://nl.wikipedia.org/wiki/Paas-_en_pinksterdatum)
and cite a [historical date table](https://www.astro.oma.be/nl/informatie/wetenschappelijke-inlichtingen/wanneer-het-pasen/de-paasdata-van-1583-tot-3000/).
The tests run offline.
