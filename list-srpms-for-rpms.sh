#!/bin/bash4 -eC
set -o pipefail

MY="$(dirname "$(realpath "$0")")"
readonly MY
. "$MY"/pkg-names-and-files-globs.sh

#set -x

rpm -qp $(getRPMForPkgnames "$@") --qf='%{SOURCERPM}\n' \
| sed -e 's:\.src\.rpm$::'
#| sort -u
