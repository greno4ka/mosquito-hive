#!/bin/bash


. "$(dirname "$0")"/rebuild-functions.sh

#set -x

rpm -qp $(getRPMForPkgnames "$@") --qf='%{SOURCERPM}\n' \
| while read f; do
    echo "${f%%.src.rpm}"
done \
| sort -u
