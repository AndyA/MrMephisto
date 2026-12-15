BEEBASM ?= $(HOME)/.local/bin/beebasm

.PHONY: all verify test
.DELETE_ON_ERROR:

all: verify

test: verify
	sh tests/check_high_bit_string.sh "$(BEEBASM)"
	sh tests/check_print_inline.sh "$(BEEBASM)"
	sh tests/check_sprite_rows.sh "$(BEEBASM)"

verify: out/Mephis
	@set -e; \
	expected=$$(shasum -a 256 ref/files/Mephis_); \
	actual=$$(shasum -a 256 $<); \
	if [ "$${expected%% *}" != "$${actual%% *}" ]; then \
		echo "SHA-256 mismatch: $< differs from ref/files/Mephis_" >&2; \
		exit 1; \
	fi; \
	echo "SHA-256 verified: $<"

out/Mephis: Mephis.asm | out
	$(BEEBASM) -i $< -o $@

out:
	mkdir -p $@
