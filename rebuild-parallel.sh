#!/bin/bash

readonly MY="$(dirname "$0")"

for p in "$@"; do
    "$MY"/rebuild-helper-one.sh "$p"
done
