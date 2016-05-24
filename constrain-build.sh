#!/bin/bash4

set -e

export LC_ALL=C

# Input:
readonly WHAT="$1"
readonly REL=src-ufb-"$WHAT"-inv

# Output:
# TODO: use temp file
readonly WORKSET="$2"

make "$REL"

./closure "$REL" "$WORKSET"
