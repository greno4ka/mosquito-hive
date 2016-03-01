#!/bin/bash

#set -x

readonly affected="$(sed -e '/affected/,$ { p; }; d' < "$1" | sed -e '1d; /\t/ {p ;}; d' | cut --fields=1)"

cd "$(dirname "$0")"

. rebuild-functions.sh

while read exactP; do
    if echo "$affected" \
	| fgrep -q --line-regexp "$(pkgnameWithoutVerRel "$exactP")"
    then echo "$exactP"
    fi
done
