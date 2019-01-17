#!/bin/bash4 -eC
set -o pipefail

#set -x

MY="$(dirname "$(realpath "$0")")"
readonly MY

readonly EVENTS_LOG="$1"; shift
AFFECTED="$("$MY"/print-section_affected "$EVENTS_LOG" | cut --fields=1)"
readonly AFFECTED

. "$MY"/pkg-names-and-files-globs.sh

while read exactP; do
    if fgrep -q -x "$(pkgnameWithoutVerRel "$exactP")" <<< "$AFFECTED"
    then
	echo "$exactP"
    fi
done
