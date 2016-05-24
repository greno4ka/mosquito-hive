#!/bin/bash4

readonly current=success
readonly previous=~/beehive-logs/2016-04-06/success

readonly PATTERN='^((Requires|Provides): |(Adding|Removing) .* dep)'

mkdir -p grep-{current,previous}

for l in "$current"/*; do
    p="${l##$current/}"

    # Please manually de-activate this if the PATTERN has changed:
    [[ -e grep-current/"$p" ]] && continue

    egrep "$PATTERN" <"$l" >grep-current/"$p"
    egrep "$PATTERN" <"$previous/$p" >grep-previous/"$p"
done

# Then, to view, run for example:
#
#   diff -dr -U0 grep-{previous,current} | less
