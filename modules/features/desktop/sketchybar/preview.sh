if (( $# > 1 )); then
    printf 'Usage: sketchybar-preview [config-directory]\n' >&2
    exit 2
fi

config_dir="${1:-$PWD/config}"
if [[ $# == 0 && ! -x "$config_dir/sketchybarrc" ]]; then
    config_dir="$PWD/modules/features/desktop/sketchybar/config"
fi
if [[ ! -x "$config_dir/sketchybarrc" ]]; then
    printf 'No executable sketchybarrc in %s\n' "$config_dir" >&2
    exit 1
fi
config_dir="$(cd -- "$config_dir" && pwd -P)"

export SKETCHYBAR_SETTINGS="${SKETCHYBAR_SETTINGS:-${XDG_CONFIG_HOME:-$HOME/.config}/sketchybar/bar_config.lua}"
if [[ "$SKETCHYBAR_SETTINGS" != /* ]]; then
    SKETCHYBAR_SETTINGS="$PWD/$SKETCHYBAR_SETTINGS"
fi
if [[ ! -r "$SKETCHYBAR_SETTINGS" ]]; then
    printf 'No generated bar settings at %s; activate Home Manager or set SKETCHYBAR_SETTINGS.\n' "$SKETCHYBAR_SETTINGS" >&2
    exit 1
fi

label=org.nix-community.home.sketchybar
domain="gui/$UID"
service="$domain/$label"
agent="$HOME/Library/LaunchAgents/$label.plist"
restore_agent=false
preview_pid=

cleanup() {
    local status=$?
    trap '' HUP INT TERM
    if [[ -n "$preview_pid" ]]; then
        kill -TERM -- "-$preview_pid" 2>/dev/null || true
        wait "$preview_pid" 2>/dev/null || true
    fi
    if "$restore_agent" && ! /bin/launchctl print "$service" >/dev/null 2>&1; then
        if ! /bin/launchctl bootstrap "$domain" "$agent"; then
            printf 'Could not restore the managed SketchyBar agent from %s\n' "$agent" >&2
            status=1
        fi
    fi
    exit "$status"
}
trap cleanup EXIT
trap 'exit 129' HUP
trap 'exit 130' INT
trap 'exit 143' TERM

if /bin/launchctl print "$service" >/dev/null 2>&1; then
    if [[ ! -r "$agent" ]]; then
        printf 'Cannot safely stop SketchyBar: no launch agent file at %s\n' "$agent" >&2
        exit 1
    fi
    restore_agent=true
    /bin/launchctl bootout --wait "$service"
fi

set -m
sketchybar --config "$config_dir/sketchybarrc" &
preview_pid=$!
wait "$preview_pid"
