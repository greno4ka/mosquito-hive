#!/bin/bash4 -e

for p in "$@"; do
    mosquito-rebuild1 "$p"
done
