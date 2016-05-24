#!/bin/bash4

#set -x

readonly EVENTS_LOG="$1"

readonly MY="$(dirname "$0")"

readonly affected="$("$MY"/print-section_affected "$EVENTS_LOG" | cut --fields=1)"

cd "$MY"

. rebuild-functions.sh

while read exactP; do
    if echo "$affected" \
	| fgrep -q --line-regexp "$(pkgnameWithoutVerRel "$exactP")"
    then echo "$exactP"
    fi
done
