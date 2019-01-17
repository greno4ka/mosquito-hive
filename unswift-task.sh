#!/bin/bash4 -e
set -o pipefail

# unswift-task.sh: rebuild built subtasks from a task (in that order)

MY="$(dirname "$(realpath "$0")")"
readonly MY
. "$MY"/pkg-names-and-files-globs.sh

taskN="$1"
shift

rsync -aHvP --delete-after --relative vegro.alt:/tasks/"$taskN"/./build/*/x86_64/srpm ./

mkdir -p error success
for f in $(for x in build/*/x86_64/srpm/*.src.rpm; do echo "$x"; done | sort -k2 -t/ -n); do
    subtask="${f#build/}"
    subtask="${subtask%%/*}"
    exactP="$(basename "${f%%.src.rpm}")"
    p="$(pkgnameWithoutVerRel "$exactP")"

    #echo -n "$exactP "
    # Shorter message is more human-readable:
    echo -n "$subtask $p "

    # If there has been a SUCCESSful build already,
    # we want to SKIP based on $p (without ver-rel).
    #
    # If it is known that the package FAILED TO BUILD in Sisyphus,
    # we want to SKIP based on $exactP: perhaps,
    # it has been fixed already in a new release.
    if fgrep -q --line-regexp "$p"$'\n'"$exactP" < srpms-to-skip; then
	echo SKIP
	continue
    fi

    if ./hsh "$f" &> hsh-rebuild-"$exactP".log; then
	echo SUCCESS
	mv hsh-rebuild-"$exactP".log success/"$exactP"
    else
	echo ERROR
	mv hsh-rebuild-"$exactP".log error/"$exactP"
    fi
done
