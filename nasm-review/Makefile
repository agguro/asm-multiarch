AS = as
LD = ld

.PHONY: check smoke
check:
	@set -eu; tmp=$$(mktemp -d); trap 'rm -rf "$$tmp"' EXIT; \
	count=0; while read -r status bits src; do \
	    [ "$$status" != status ] || continue; \
	    $(AS) --fatal-warnings --$$bits -o "$$tmp/unit.o" "$$src"; \
	    objdump -dr "$$tmp/unit.o" >/dev/null; \
	    readelf -hSr "$$tmp/unit.o" >/dev/null; \
	    count=$$((count+1)); \
	done < status.tsv; echo "$$count sources checked"

smoke:
	@set -eu; tmp=$$(mktemp -d); trap 'rm -rf "$$tmp"' EXIT; \
	$(AS) --64 -o "$$tmp/hello.o" examples/basics/hello.s; \
	$(LD) -o "$$tmp/hello" "$$tmp/hello.o"; \
	printf 'Hello world!\n' > "$$tmp/expected"; \
	"$$tmp/hello" > "$$tmp/output"; cmp "$$tmp/expected" "$$tmp/output"
