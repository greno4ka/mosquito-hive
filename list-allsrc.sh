#!/bin/bash4
# Basically, the inverse to ./list-allbin.sh.
set -e
set -o pipefail

sort -u \
| join -1 1 /space/ALT/Sisyphus/files/list/bin.list - \
    -o 1.5 \
| sort -u \
| join -2 3 - <(sort -k3 /space/ALT/Sisyphus/files/list/src.list) -o 2.1 \
| sort -u
