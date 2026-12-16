BEEBASM ?= $(HOME)/.local/bin/beebasm
DFSIMAGE ?= $(HOME)/bin/dfsimage

DFS_FILES := ref/files/!BOOT ref/files/Meph-L ref/files/Mephist
DFS_INF_FILES := $(addsuffix .inf,$(DFS_FILES))
SSD_IMAGE := out/MrMephisto.ssd

.PHONY: all verify test ssd clean
.DELETE_ON_ERROR:

all: verify

test: verify
	python3 -m unittest discover -s tests -p 'test_*.py'
	sh tests/check_high_bit_string.sh "$(BEEBASM)"
	sh tests/check_print_inline.sh "$(BEEBASM)"
	sh tests/check_sprite_rows.sh "$(BEEBASM)"
	sh tests/check_object_scripts.sh "$(BEEBASM)"
	sh tests/check_sound.sh "$(BEEBASM)"
	sh tests/check_envelope.sh "$(BEEBASM)"

ssd: $(SSD_IMAGE)

$(SSD_IMAGE): $(DFS_FILES) $(DFS_INF_FILES) out/Mephis | out
	rm -f "$@"
	$(DFSIMAGE) import --new -80 -S --title=MEPH-L --bootopt=EXEC --sequence=1 "$@" \
		--load-address=000000 --exec-address=000000 --locked --dfs-name='$$.!BOOT' 'ref/files/!BOOT' \
		--load-address=001900 --exec-address=008023 --locked --dfs-name='$$.Meph-L' ref/files/Meph-L \
		--load-address=001A00 --exec-address=004D00 --locked --dfs-name='$$.Mephis?' out/Mephis \
		--load-address=001900 --exec-address=001900 --locked --dfs-name='$$.Mephist' ref/files/Mephist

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

clean:
	rm -f out/*