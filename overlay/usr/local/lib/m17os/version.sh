# shellcheck shell=sh
# version.sh - release version comparison
# Part of m17-hotspot-os. Based on Pi-Star OS (MW0MWZ), GPL-2.0.

# version_gt A B - true if version A is newer than version B. Versions are
# dot-separated numbers (YYYY.MM.DD.N) compared field by field. Missing or
# non-numeric fields count as 0.
version_gt() {
	a="$1"
	b="$2"
	while [ -n "$a" ] || [ -n "$b" ]; do
		fa="${a%%.*}"
		fb="${b%%.*}"
		case "$a" in *.*) a="${a#*.}" ;; *) a="" ;; esac
		case "$b" in *.*) b="${b#*.}" ;; *) b="" ;; esac
		case "$fa" in ""|*[!0-9]*) fa=0 ;; esac
		case "$fb" in ""|*[!0-9]*) fb=0 ;; esac
		[ "$fa" -gt "$fb" ] && return 0
		[ "$fa" -lt "$fb" ] && return 1
	done
	return 1
}

# Releases this hotspot rolled back from, one "VERSION DATE" per line.
# Automatic updates skip them (m17os-upgrade --auto), so a release that
# fails here isn't installed, failed and rolled back again every night; a
# newer release is still installed. The file is on /data itself, not the
# /var/lib/m17os bind mount, because the boot watchdog can roll back before
# the bind mounts are up. It is kept to its last 20 entries.
ROLLED_BACK_FILE="${M17OS_ROLLED_BACK:-/data/var/lib/m17os/rolled-back}"

# rolled_back_when VERSION - print the date this hotspot rolled back from
# VERSION; false if it never did
rolled_back_when() {
	[ -n "$1" ] && [ -f "$ROLLED_BACK_FILE" ] || return 1
	awk -v v="$1" '$1 == v { d = $2; found = 1 } END { if (found) print d; exit !found }' "$ROLLED_BACK_FILE"
}

# rolled_back_record VERSION - record a rollback from VERSION, today
rolled_back_record() {
	[ -n "$1" ] || return 0
	dir="${ROLLED_BACK_FILE%/*}"
	[ -d "$dir" ] || { mkdir -p "$dir" && chmod 0700 "$dir"; } 2>/dev/null || return 1
	{
		[ -f "$ROLLED_BACK_FILE" ] && awk -v v="$1" '$1 != v' "$ROLLED_BACK_FILE"
		echo "$1 $(date +%Y-%m-%d)"
	} | tail -n 20 > "$ROLLED_BACK_FILE.tmp" && mv "$ROLLED_BACK_FILE.tmp" "$ROLLED_BACK_FILE"
}

# rolled_back_forget VERSION - drop VERSION from the list (a deliberate
# install of it)
rolled_back_forget() {
	rolled_back_when "$1" >/dev/null || return 0
	awk -v v="$1" '$1 != v' "$ROLLED_BACK_FILE" > "$ROLLED_BACK_FILE.tmp" &&
		mv "$ROLLED_BACK_FILE.tmp" "$ROLLED_BACK_FILE"
}
