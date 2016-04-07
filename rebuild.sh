#!/bin/bash

readonly MY="$(dirname "$0")"

export search_files=/ALT/Sisyphus/files/SRPMS

for p in "$@"; do
    "$MY"/rebuild-helper-one.sh "$p"
done
