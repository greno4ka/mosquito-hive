#!/bin/bash4 -e
set -o pipefail
# Print the command so that the user knows it; among other things:
# * whether parallel is used;
# * what arguments are read;
# * where (and whether) the general log is saved:
set -x

time \
    xargs -I'{}' \
    -- \
    mosquito-rebuild1
