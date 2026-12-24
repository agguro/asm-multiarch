# Only directories with explicit reviewed selections are eligible.
JOBS ?= 4
.PHONY: all audit check test rebuild clean debug release
all check test rebuild clean debug release:
	@set -e; entries=$$(python3 -BE tools/audit.py --list); \
	printf '%s\n' "$$entries" | while read -r dir selection; do \
	    target=$@; \
	    case "$$target" in \
	        rebuild) $(MAKE) -C "$$dir" clean; target=$$selection ;; \
	        test) target=$$selection ;; \
	    esac; \
	    echo "$$dir $$target"; \
	    $(MAKE) -C "$$dir" -j$(JOBS) "$$target" || exit 1; \
	done
audit:
	python3 -BE tools/audit.py
