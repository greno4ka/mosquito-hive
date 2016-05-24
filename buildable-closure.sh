#!/bin/bash4

set -e
set -x

# Perhaps, put/take them from env:
readonly TOBUILD="$1"
# readonly WORKSET="$2"
# readonly WORKCONSTRAINTS="$3"
readonly WORKSET="$TOBUILD".buildable
readonly WORKCONSTRAINTS="$TOBUILD".constraints

readonly MY="$(dirname "$0")"

readonly new="$(cat)"
echo -E "$new" >> "$WORKSET"
# ...and run the pipe after WORKSET has been updated:

# First, update WORKCONSTRAINTS:
# throw away the ones that have been satisfied by by $new.
#
# (Giving the intermediate result in argv could help accomplish the needed
# synchronisation:
# WORKCONSTRAINTS would be overwritten only after it is used.
# But such argv is too long for grep... so using the bash's "inplace file".)
{ fgrep -x -v -f <("$MY"/restrict-rel-2 <(echo -E "$new") < "$WORKCONSTRAINTS") \
    < "$WORKCONSTRAINTS" \
    || [[ $? == 1 ]]
} | sponge "$WORKCONSTRAINTS"

# Then, output the list of the newly buildable srpms
# (those that have just got unconstrained
# and have not already been in WORKSET):
cut -d' ' --fields=1 < "$WORKCONSTRAINTS" | sort -u \
    | comm -2 -3 "$TOBUILD" - \
    | { fgrep -x -v -f "$WORKSET" || [[ $? == 1 ]]; } \
    | ifne "$0" "$@"
