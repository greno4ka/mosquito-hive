#!/bin/bash4

set -e

# Take them from env:
#readonly WORKSET="$1"
#readonly REL="$2"

sort -u \
| {
    readonly new="$(cat)"
    echo -E "$new" >> "$WORKSET"
    # and run the pipe after WORKSET has been updated
    echo -E "$new" | join - "$REL" -o 2.2 \
    | { fgrep -v --line-regexp -f "$WORKSET" || [[ $? == 1 ]]; } \
    | ifne "$0"
}
