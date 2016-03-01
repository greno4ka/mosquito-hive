#!/bin/bash

. "$(dirname "$0")"/rebuild-functions.sh

search_files=/space/ALT/Sisyphus/files/SRPMS

mkdir -p error success
for p in "$@"; do
    f="$(getFileForPkgname "$p")"
    exactP="$(basename "${f%%.src.rpm}")"

    #echo -n "$exactP "
    # Shorter message is more human-readable:
    echo -n "$p "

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
