#!/bin/bash4 -eC
set -o pipefail

MY="$(dirname "$(realpath "$0")")"
readonly MY

. "$MY"/rebuild-functions.sh

getRPMForPkgnames "$@"
