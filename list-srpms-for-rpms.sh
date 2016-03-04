#!/bin/bash


. "$(dirname "$0")"/rebuild-functions.sh

#set -x

rpm -qp $(getRPMForPkgnames "$@") --qf='%{SOURCERPM}\n' \
| sed -e 's:\.src\.rpm$::' \
| sort -u
