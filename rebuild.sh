#!/bin/bash4 -e

for p in "$@"; do
    mosquito-rebuild-helper-one "$p"
done
