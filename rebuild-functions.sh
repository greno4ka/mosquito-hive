shopt -s extglob

getFileForPkgname() {
    local prefix_extglob="$1"
    local p="$2"
    local suffix_extglob="$3"

    for f in $prefix_extglob"$p"-*([^-])-*([^-])$suffix_extglob; do
	echo "$f"
	# Usually, we expect only a single file.
	return
    done
}

getRPMForPkgnames() {
    for p in "$@"; do
	getFileForPkgname \
	    '/ALT/Sisyphus/@(x86_64|noarch)/RPMS.classic'/ \
	    "$p" \
	    '.*([^.]).rpm'
    done
}

pkgnameWithoutVerRel() {
    echo "${1%%-*([^-])-*([^-])}"
}
