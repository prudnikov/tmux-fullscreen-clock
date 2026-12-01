#!/usr/bin/env bash
# tmux-fullscreen-clock: show a clock in tmux only while macOS hides its own,
# that is while the terminal is in full screen.
#
# Provides:
#   #{@fullscreen}         1 while a full screen app is showing, otherwise 0
#   #{fullscreen_clock}    a placeholder in status-left or status-right that
#                          becomes the clock in full screen and nothing otherwise

plugin_folder="$(cd "$(dirname "$0")" && pwd)"
CLOCK_PLACEHOLDER="#{fullscreen_clock}"
DEFAULT_CLOCK_FORMAT="%a %d %b %H:%M"
DEFAULT_CHECK_INTERVAL_SECONDS=3

# Reads a global tmux option, or prints the default when it is not set
get_option() {
	local option_name="$1"
	local default_value="$2"
	local value
	value="$(tmux show-option -gqv "$option_name")"
	echo "${value:-$default_value}"
}

# Replaces the placeholder in a status option (status-left or status-right) with the clock
replace_placeholder_in() {
	local status_option="$1"
	local clock_when_full_screen="$2"
	local current_value
	current_value="$(tmux show-option -gqv "$status_option")"
	if [[ "$current_value" == *"$CLOCK_PLACEHOLDER"* ]]; then
		tmux set-option -g "$status_option" "${current_value//"$CLOCK_PLACEHOLDER"/$clock_when_full_screen}"
	fi
}

clock_format="$(get_option @fullscreen_clock_format "$DEFAULT_CLOCK_FORMAT")"
check_interval_seconds="$(get_option @fullscreen_clock_interval "$DEFAULT_CHECK_INTERVAL_SECONDS")"

# Commas would end the #{?...} check early, so they are escaped as "#,"
escaped_clock_format="${clock_format//,/#,}"
clock_when_full_screen="#{?#{==:#{@fullscreen},1},${escaped_clock_format},}"
replace_placeholder_in status-left "$clock_when_full_screen"
replace_placeholder_in status-right "$clock_when_full_screen"

# Full screen can only be detected on macOS. Elsewhere the clock stays hidden.
if [ "$(uname)" != "Darwin" ] || ! command -v osascript >/dev/null; then
	tmux set-option -g @fullscreen 0
	exit 0
fi

# Start the watcher in the background. It replaces any watcher from an earlier config load.
"$plugin_folder/scripts/watch-full-screen.sh" "$check_interval_seconds" </dev/null >/dev/null 2>&1 &
disown
