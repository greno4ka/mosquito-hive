#!/bin/bash4 -e
set -o pipefail

readonly JOBS="$1"; shift
readonly NPROCS="$1"; shift

time \
    parallel --jobs "$JOBS" --load "$(( NPROCS - 1 ))" \
    --ungroup \
    --halt 1 \
    -- \
    mosquito-rebuild1 '-{%}' '{}'
