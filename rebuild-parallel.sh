#!/bin/bash

readonly JOBS="$1"
shift
readonly NPROCS="$1"
shift

readonly MY="$(dirname "$0")"

time \
    parallel --jobs "$JOBS" --load "$(( NPROCS - 1 ))" \
    --eta \
    "$MY/rebuild-helper-one.sh -{%} {}" \
    ::: "$@"
