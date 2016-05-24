#!/bin/bash4

# THERE IS NO NEED TO USE THIS SCRIPT
# BECAUSE THE MAKEFILE DOES ALL THIS
# ALREADY!

set -e

set -x

export LC_ALL=C

# Input:
readonly WHAT="$1"
# Output:
readonly TOBUILD="$2"

#readonly MY="$(dirname "$0")"

make src-list-"$WHAT" src-ufb-"$WHAT"
cp src-list-"$WHAT" "$TOBUILD"
fgrep -x -v -f SOLVED.constraints < src-ufb-"$WHAT" > "$TOBUILD".constraints
sed -e 's:$: FTBFS:' < src-list-FTBFS >> "$TOBUILD".constraints

# Then, invoke:
# WARNING: it'll overwrite "$TOBUILD".constraints and--of course--"$TOBUILD".buildable
#echo -n | "$MY"/buildable.sh "$TOBUILD"

# or (if you have a manually crafted initial list of buildable src packages):
#cat buildable-srcpkgs.manual | "$MY"/buildable.sh "$TOBUILD"
