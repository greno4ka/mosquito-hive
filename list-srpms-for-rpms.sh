#!/bin/bash4 -eC
set -o pipefail

MY="$(dirname "$(realpath "$0")")"
readonly MY
. "$MY"/rebuild-functions.sh

#set -x

rpm -qp $(getRPMForPkgnames "$@") --qf='%{SOURCERPM}\n' \
| sed -e 's:\.src\.rpm$::'
#| sort -u
