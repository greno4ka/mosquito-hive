#!/bin/bash4 -e

. "$(dirname "$0")"/rebuild-functions.sh

rebuild_helper_one() {
    local num=
    case "$1" in
	-*([0-9])) num="${1#-}"; shift;;
    esac

    local -r p="$1"
    shift

    # Shorter message is more human-readable
    # (and can be printed earlier):
    echo ${num:+"[$num]"} "$p" start

    # If there has been a SUCCESSful build already,
    # we want to SKIP based on $p (without ver-rel).
    if fgrep -q --line-regexp "$p" < srpms-to-skip; then
	echo "$p" SKIP
	exit 0
    fi


    if [[ -z "$SRPMDIR" ]]; then
	SRPMDIR=/ALT/Sisyphus/files/SRPMS
    fi

    mkdir -p error success

    local -r f="$(getFileForPkgname "$SRPMDIR"/ "$p" .src.rpm)"
    local -r exactP="$(basename "${f%%.src.rpm}")"

    #echo "$exactP start"

    # If it is known that the package FAILED TO BUILD in Sisyphus,
    # we want to SKIP based on $exactP: perhaps,
    # it has been fixed already in a new release.
    if fgrep -q --line-regexp "$exactP" < srpms-to-skip; then
	echo "$exactP" SKIP
	exit 0
    fi

    if ./hsh ${num:+--number=$num} ~/hasher$num "$f" &> hsh$num-rebuild-"$exactP".log; then
	echo ${num:+"[$num]"} "$exactP" SUCCESS
	mv hsh$num-rebuild-"$exactP".log success/"$exactP"
    else
	echo ${num:+"[$num]"} "$exactP" ERROR
	mv hsh$num-rebuild-"$exactP".log error/"$exactP"
    fi

    echo "$exactP" >>built-srpms
}

rebuild_helper_one "$@"
