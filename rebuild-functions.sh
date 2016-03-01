shopt -s extglob

getFileForPkgname() {
    for f in $search_files/"$1"-*([^-])-*([^-]).*([^.]).rpm; do
	echo "$f"
	# Usually, we expect only a single file.
	return
    done
}

getRPMForPkgnames() {
    local search_files='/space/ALT/Sisyphus/@(x86_64|noarch)/RPMS.classic'

    for p in "$@"; do
	getFileForPkgname "$p"
    done
}

pkgnameWithoutVerRel() {
    echo "${1%%-*([^-])-*([^-])}"
}
