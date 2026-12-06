#!/usr/bin/env bash

SCRIPT_NAME=$(basename "$(readlink -f "${BASH_SOURCE[0]}")")
EXTENSION='window-calls@domandoman.xyz'
WM_CLASS="$1"
CMD="$2"

usage() {
	cat <<-EOF
	Usage: $SCRIPT_NAME <wm_class> <command>
	EOF
}

log() {
	local priority=$1
	shift
	if [[ "$priority" -le '3' ]]; then
		if ! command -v notify-send; then
			logger --tag "$SCRIPT_NAME" --priority '4' "Unable to notify the user: notify-send not available"
		fi
		notify-send "$*" || logger --tag "$SCRIPT_NAME" --priority "$priority" "Command notify-send failed to notify the user"
	fi
	logger --tag "$SCRIPT_NAME" --priority "$priority" "$*"
}

if [[ "$#" -gt 2 || -z "$WM_CLASS" || -z "$CMD" ]]; then
	usage
	exit 1
fi

if ! gnome-extensions list --enabled | grep -qx "$EXTENSION"; then
	log '3' "Unable to run: This script requires the $EXTENSION extension"
	exit 1
fi

id=$(dbus-send --session \
	--print-reply=literal \
	--dest=org.gnome.Shell \
	/org/gnome/Shell/Extensions/Windows org.gnome.Shell.Extensions.Windows.List |
	jq -c ".[] | select (.in_current_workspace == true and .wm_class == \"$WM_CLASS\") | .id")

if [ -z "$id" ]; then
	log '6' "Running $CMD"
	eval exec "$CMD"
else
	dbus-send --session \
	--print-reply=literal \
	--dest=org.gnome.Shell \
	/org/gnome/Shell/Extensions/Windows org.gnome.Shell.Extensions.Windows.Activate \
	uint32:"$id"
fi
