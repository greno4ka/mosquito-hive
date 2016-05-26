#!/bin/bash4 -e
set -o pipefail

time \
    xargs -I'{}' \
    -- \
    mosquito-rebuild1
