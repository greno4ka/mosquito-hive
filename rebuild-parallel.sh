#!/bin/bash4 -e
set -o pipefail
# Print the command so that the user knows it; among other things:
# * whether parallel is used;
# * what arguments are read;
# * where (and whether) the general log is saved:
set -x

readonly JOBS="$1"; shift
readonly NPROCS="$1"; shift

time \
    parallel --jobs "$JOBS" --load "$(( NPROCS - 1 ))" \
    --ungroup \
    --halt 1 \
    -- \
    mosquito-rebuild1 '-{%}' '{}'
