#!/bin/bash4
set -e
set -o pipefail

sort -u \
| join - /space/ALT/Sisyphus/files/list/src.list -o 2.3 \
| sort -u \
| join -1 5 <(sort -k5 </space/ALT/Sisyphus/files/list/bin.list) - \
    -o 1.1 \
| egrep -v -e '-debuginfo$$'
