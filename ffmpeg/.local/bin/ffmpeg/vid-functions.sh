# Shared helper for vid-* commands. Source it; do not execute it.
# Convention: input path from $1 or stdin, only the output path on stdout,
# everything else (ffmpeg progress, errors) on stderr.

vid_in() {
	if [ -n "$1" ]; then
		printf '%s\n' "$1"
	else
		head -n1
	fi
}

VID_TMP="${TMPDIR:-/tmp}/vid-pipe"

# Decided at source time: vid_out runs inside $(...), where stdout is never a tty.
if [ -t 1 ]; then VID_LAST=1; else VID_LAST=0; fi

# -s / --save as the first argument: keep this step's output next to the
# source even when piped. Sourced without arguments, so this sees (and
# shifts) the calling script's own arguments.
VID_SAVE=0
case "$1" in
	-s|--save) VID_SAVE=1; shift ;;
esac

# vid_base IN -> name stem (no extension) the final output should carry.
# For a temp intermediate it is read from its .src sidecar (original dir and
# name plus the suffixes applied so far); otherwise the input's own stem.
vid_base() {
	local in="$1"
	case "$in" in
		"$VID_TMP"/*)
			if [ -f "${in%.*}.src" ]; then
				cat "${in%.*}.src"
				return
			fi
			;;
	esac
	printf '%s\n' "${in%.*}"
}

# vid_out IN SUFFIX EXT -> output path.
# Last step (stdout is a terminal) or -s given: next to the original source, accumulated name.
# Middle step (stdout is piped): $VID_TMP/<7-char sha>EXT, plus a .src sidecar
# holding the stem to use for the final output. The sha covers the input's
# abs path, size, mtime and the suffix.
vid_out() {
	local in="$1" suffix="$2" ext="$3" base sha
	base=$(vid_base "$in")
	if [ "$VID_LAST" = 1 ] || [ "$VID_SAVE" = 1 ]; then
		printf '%s\n' "${base}${suffix}${ext}"
	else
		sha=$(printf '%s|%s|%s' "$(readlink -f "$in")" "$(stat -c '%s %Y' "$in")" "$suffix" | sha1sum | cut -c1-7)
		mkdir -p "$VID_TMP"
		printf '%s' "${base}${suffix}" > "$VID_TMP/${sha}.src"
		printf '%s\n' "$VID_TMP/${sha}${ext}"
	fi
}

# vid_cleanup IN: delete IN (and its sidecar) if it is a temp intermediate.
# Call after the step succeeded.
vid_cleanup() {
	case "$1" in
		"$VID_TMP"/*) rm -f "$1" "${1%.*}.src" ;;
	esac
}
