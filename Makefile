MY=.
SHELL=/bin/bash4
export LC_ALL=C


all: src-list-python3 src-list-python3.constraints
	cp -v src-list-python3.buildable{,.orig} ||:
#	echo python3 >src-list-python3.buildable
	cp -v src-list-python3.constraints{,.orig} ||:
	./buildable-closure.sh $<

src-list-python3: events.5.1.log
	./print-section_affected events.5.1.log \
	| ./strip-comments-from-affected.sh \
	| sort -u \
	>$@

src-list-%.constraints: src-ufb-% src-list-FTBFS
	cat $^ \
	| sort -k1 \
	>$@

# Sometimes you'll need to update it.
ufb-1.xz:
	rm -f $@
	wget http://git.altlinux.org/beehive/stats/Sisyphus-x86_64/$@

ftbfs-since_%:
	wget http://git.altlinux.org/beehive/stats/Sisyphus-$*/ftbfs-since
	mv -vf ftbfs-since $@

src-list-FTBFS: ftbfs-since_x86_64 ftbfs-since_i586
	cat $^ \
	| sort -k1 -u \
	>$@

ufb-1-%: src-list-% ufb-1.xz
	xzcat ufb-1.xz | $(MY)/restrict-rel-1 $< > $@

ufb-%: bin-list-% ufb-1-%
	$(MY)/restrict-rel-2 $< < ufb-1-$* > $@

bin-list_ufb-%: ufb-%
	cut -d' ' --fields=2 < $< | sort -u > $@

bin-src-list_%: bin-list_%
	paste $< <(xargs $(MY)/list-srpms-for-rpms.sh < $< | $(MY)/stripVerRel) > $@

# TODO: use the following.
# An alternative implementation of the bin-src map:
bin-src.list: bin.list src.list
	sort -k5 bin.list \
	| join -1 5 -2 3 - <(sort -k3 src.list) -o 1.1,2.1 \
	| sort -k1 \
	> $@

src-ufb-%: bin-src-list_ufb-% ufb-%
	sort -k2 < ufb-$* | join -1 2 - $< -o 1.1,2.2 | sort -u | sort -k1 > $@


bin-list-python3_so: events.5.1.log
	$(MY)/print-section_unmets $< | cut -d'#' --fields=1 | sort -u \
	| join -t$$'\t' -2 2 - <(sort -t$$'\t' -k2 < /space/ALT/Sisyphus/x86_64/base/contents_index) \
	| egrep '/python3.*/.*\.so$$' \
	| cut -d$$'\t' --fields=1 \
	| fgrep -x -v python3-test \
	| uniq \
	> $@

src-list-%: bin-list-%
	$(MY)/list-srpms-for-rpms.sh $$(cat $<) | sort -u | $(MY)/stripVerRel \
	> $@

bin-list-libpython3: events.5.1.log
	fgrep libpython $< | cut -d"#" -f1 | sort -u \
	| grep -v -e '-debuginfo$$' \
	> $@

# All binary packages with unmets:
bin-list-python3: events.5.1.log
	./print-section_unmets $< \
	| cut -d"#" -f1 | sort -u \
        | grep -v -e '-debuginfo$$' \
        > $@


bin-list-python3_too_early: bin-list-libpython3 bin-list-python3_so
	cat $^ \
	| sort -u > $@

bin-list-python3_too_early-with-extra: bin-list-python3_too_early bin-list-python3_too_early.extra
	cat $^ | sort -u \
	> $@

# This rule was used to help to order the 1st stage python3 rebuild.
# The idea was like that:
#
# python3_too_early must be built on 2nd stage in a single task.
# We want to be able to run that task in test-only mode as early as possible.
#
# All python3-* build-deps of the pkgs from python3_too_early must be rebuilt
# on the 1st stage to be usable on 2nd stage.
#
# And here we compute the list of such deps (to rebuild them on 1st stage first).
#
# % is meant to be python3_too_early in the case described.
src-list-tobuild-%: src-ufb-1-% src-list-%
	cut -d' ' -f2 $< | sort -u \
	| join - <($(MY)/strip-comments-from-affected.sh < python3-pkgs-list) \
	| fgrep -v -x -f src-list-$* \
	> $@

nodes-of-cycles-%: %
	join -1 2 <(sort -k2 < $<) $< -o 1.1,2.2 \
	| egrep -x '(.*) \1' | cut -d' ' --fields=1 \
	| sort -u > $@

%-inv: %
	$(MY)/invert-rel < $< \
	| sort -k1 > $@

nonbuildable-%: nodes-of-cycles-% %-inv
	$(MY)/closure $*-inv $@ < $<

buildable-%: nonbuildable-% %
	comm -1 -3 <(sort -u < $<) <(cut -d' ' --fields=1 $* | sort -u) \
	> $@
