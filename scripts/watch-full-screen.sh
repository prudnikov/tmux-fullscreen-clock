#!/usr/bin/env bash
# Checks every few seconds whether macOS is showing a full screen app,
# and stores the answer in the global tmux option @fullscreen (1 or 0).
# When the answer changes, the status line is redrawn right away.
#
# Only one watcher runs per tmux server: each watcher stores its process id in
# @fullscreen_clock_watcher_pid and stops when a newer watcher replaces it.
# It also stops when the tmux server exits.

check_interval_seconds="$1"
scripts_folder="$(cd "$(dirname "$0")" && pwd)"
detection_script="$scripts_folder/full-screen-active.js"

redraw_all_status_lines() {
	tmux list-clients -F '#{client_name}' 2>/dev/null | while read -r client_name; do
		tmux refresh-client -S -t "$client_name" 2>/dev/null
	done
}

tmux set-option -g @fullscreen_clock_watcher_pid "$$"
last_state=""

while true; do
	current_watcher_pid="$(tmux show-option -gqv @fullscreen_clock_watcher_pid)" || exit 0
	if [ "$current_watcher_pid" != "$$" ]; then
		exit 0
	fi

	current_state="$(osascript -l JavaScript "$detection_script" 2>/dev/null)"
	if [ "$current_state" != "1" ]; then
		current_state="0"
	fi

	if [ "$current_state" != "$last_state" ]; then
		tmux set-option -g @fullscreen "$current_state" || exit 0
		redraw_all_status_lines
		last_state="$current_state"
	fi

	sleep "$check_interval_seconds"
done
