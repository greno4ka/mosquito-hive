#!/bin/bash4

set -e
set -x

# Perhaps, put/take them from env:
readonly TODELETE="$1"
# readonly WORKSET="$2"
readonly WORKSET="$TODELETE".deletable
readonly BINDEPS="$TODELETE".bin-deps
readonly SRCDEPS="$TODELETE".src-deps

readonly MY="$(dirname "$0")"

readonly del_bin="$(cat)"
echo -E "$del_bin" >> "$WORKSET"
# ...and run the pipe after WORKSET has been updated:

# First, update BINDEPS:
# throw away the ones that have been satisfied by by $del_bin.
#
# (Giving the intermediate result in argv could help accomplish the needed
# synchronisation:
# BINDEPS would be overwritten only after it is used.
# But such argv is too long for grep... so using the bash's "inplace file".)
{ fgrep -x -v -f <("$MY"/restrict-rel-1 <(echo -E "$del_bin") < "$BINDEPS") \
    < "$BINDEPS" \
    || [[ $? == 1 ]]
} | sponge "$BINDEPS"

# Update src deps
del_src="$(echo "$del_bin" | join bin-src-list - -o 1.2)"
{ fgrep -x -v -f <("$MY"/restrict-rel-1 <(echo -E "$del_src") < "$SRCDEPS") \
    < "$SRCDEPS" \
    || [[ $? == 1 ]]
} | sponge "$SRCDEPS"

# Then, output the list of the newly deletable srpms
# (those that have just got unconstrained
# by being not depended upon anymore
# and have not already been in WORKSET):
{
    cut -d' ' --fields=2 < "$BINDEPS"
    cut -d' ' --fields=2 < "$SRCDEPS"
    # Here, we output the bin pkgs that are still used.
    # Then, we filter them out from TODELETE.
} \
| sort -u \
    | comm -2 -3 "$TODELETE" - \
    | { fgrep -x -v -f "$WORKSET" || [[ $? == 1 ]]; } \
    | ifne "$0" "$@"
