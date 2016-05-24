#!/bin/bash4

readonly JOBS="$1"; shift
readonly NPROCS="$1"; shift

readonly MY="$(dirname "$0")"

time \
    parallel --jobs "$JOBS" --load "$(( NPROCS - 1 ))" \
    --ungroup \
    "$MY/rebuild-helper-one.sh -{%} {}" \
    ::: "$@"
