#!/bin/bash4

# while read p rest; do
#     case "$p" in
# 	'#'*) :
# 	    ;;
# 	*) echo "$p"
# 	    ;;
#     esac
# done

egrep -v '^#' | cut --fields=1
