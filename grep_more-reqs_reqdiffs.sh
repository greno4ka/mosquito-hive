#!/bin/bash4 -e
set -o pipefail

readonly current=../grep-current
readonly previous=~/beehive-logs/2016-04-04/success

readonly PATTERN='^((|\+|-)Requires: |(Adding|Removing) .* dep)'

MY="$(dirname "$(realpath "$0")")"
readonly MY
. "$MY"/pkg-names-and-files-globs.sh

main()
{

mkdir -p grep-{current,previous}

local l exactP p
for l in "$current"/*; do
    exactP="${l##$current/}"
    p="$(pkgnameWithoutVerRel "$exactP")"

    # Please manually de-activate this if the PATTERN has changed:
    if [[ -e grep-current/"$p" ]]; then
	:
    else
	#egrep "$PATTERN" <"$l" >grep-current/"$p"
	cp "$l" grep-current/"$p"
    fi

    if [[ -e ../grep-previous/"$exactP" ]]; then
	cp ../grep-previous/"$exactP" grep-previous/"$p"
    else
	zcat <"$(getFileForPkgname "$previous/" "$p" '.gz')" \
	    | egrep "$PATTERN" >grep-previous/"$p"
    fi
done

}

main "$@"

# Then, to view, run for example:
#
#   diff -dr -U0 grep-{previous,current} | less
