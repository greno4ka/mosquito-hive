SHELL=/bin/bash
#LC_ALL=C

ufb-1-%: src-list-% ufb-1.xz
	xzcat ufb-1.xz | ./restrict-rel-1 $< > $@

ufb-%: bin-list-% ufb-1-%
	./restrict-rel-2 $< < ufb-1-$* > $@

bin-list_ufb-%: ufb-%
	cut -d' ' --fields=2 < $< | sort -u > $@

bin-src-list_ufb-%: bin-list_ufb-%
	paste $< <(xargs ./list-srpms-for-rpms.sh < $< | ./stripVerRel) > $@

src-ufb-1-%: bin-src-list_ufb-1-% ufb-1-%
	sort -k2 < ufb-1-$* | join -1 2 - $< -o 1.1,2.2 | sort -u | sort -k1 > $@

src-ufb-%: src-ufb-1-% src-list-%
	./restrict-rel-2 src-list-$* < $< > $@


bin-list-python3_so: events.5.1.log
	./print-section_unmets $< | cut -d'#' --fields=1 | sort -u \
	| join -t$$'\t' -2 2 - <(sort -t$$'\t' -k2 < /ALT/Sisyphus/x86_64/base/contents_index) \
	| egrep '/python3.*/.*\.so$$' \
	| cut -d$$'\t' --fields=1 \
	| fgrep -x -v python3-test \
	| uniq \
	> $@

src-list-%: bin-list-%
	./list-srpms-for-rpms.sh $$(cat $<) | sort -u | ./stripVerRel \
	> $@

bin-list-libpython3: events.5.1.log
	fgrep libpython $< | cut -d# -f1 | sort -u \
	| grep -v -e '-debuginfo$$' \
	> $@

bin-list-python3_too_early: bin-list-libpython3 bin-list-python3_so
	cat $^ | sort -u \
	> $@

bin-list-python3_too_early-with-extra: bin-list-python3_too_early bin-list-python3_too_early.extra
	cat $^ | sort -u \
	> $@

src-list-tobuild-%: src-ufb-1-% src-list-%
	cut -d' ' -f2 $< | sort -u | join - <(./strip-comments-from-affected.sh < python3-pkgs-list) | fgrep -v -x -f src-list-$* \
	> $@
nodes-of-cycles-%: %
	join -1 2 <(sort -k2 < $<) $< -o 1.1,2.2 \
	| egrep -x '(.*) \1' | cut -d' ' --fields=1 \
	| sort -u > $@

%-inv: %
	./invert-rel < $< \
	| sort -k1 > $@

nonbuildable-%: nodes-of-cycles-% %-inv
	./closure $*-inv $@ < $<

buildable-%: nonbuildable-% %
	comm -1 -3 <(sort -u < $<) <(cut -d' ' --fields=1 $* | sort -u) \
	> $@
