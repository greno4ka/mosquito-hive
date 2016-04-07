#!/bin/bash

readonly current=/beehive/logs/Sisyphus-x86_64/current/success
readonly previous=/beehive/logs/Sisyphus-x86_64/archive/2016/0404/success

readonly PATTERN='^((|\+|-)Requires: |(Adding|Removing) .* dep)'

mkdir -p current previous

for l in "$current"/*; do
    p="${l##$current/}"

    # Please manually de-activate this if the PATTERN has changed:
    [[ -e current/"$p" ]] && continue

    egrep "$PATTERN" <"$l" >current/"$p"
    egrep "$PATTERN" <"$previous/$p" >previous/"$p"
done

# Then, to view, run for example:
#
#   diff -dr -U0 previous current | less
