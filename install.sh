#!/bin/sh
# Install the Niri Workspaces plugin for the current user.
#
# Default: copy the plugin from this checkout into Noctalia's local plugin
# directory, so the script works offline and installs exactly this revision.
# Use --source to add the public repository as a managed plugin source instead.
set -eu

PLUGIN_ID="madmedicnl/niri-workspaces"
SOURCE_NAME="madmedicnl"
REPO_URL="https://github.com/madmedicnl/noctalia-niri-workspaces"
NOCTALIA="${NOCTALIA:-noctalia}"
HERE=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
LOCAL_PLUGIN_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/noctalia/plugins/niri-workspaces"

usage() {
    cat <<'USAGE'
Usage: ./install.sh [--source | --uninstall]

  (no option)   copy niri-workspaces/ into the local Noctalia plugin directory
  --source      add madmedicnl/noctalia-niri-workspaces as a Noctalia plugin source
  --uninstall   disable the plugin and remove the local copy
  --help        show this text

Environment:
  NOCTALIA      path to the noctalia binary (default: noctalia)

After installing, add "Niri Workspaces" from Settings -> Bar -> Add widget.
If you use a fork whose CLI is not "niri" (noriwm), set its plugin setting
"Compositor command" to that binary.
USAGE
}

need_noctalia() {
    if ! command -v "$NOCTALIA" >/dev/null 2>&1; then
        echo "install.sh: $NOCTALIA is not on PATH" >&2
        exit 1
    fi
}

enable() {
    "$NOCTALIA" msg plugins enable "$PLUGIN_ID" 2>/dev/null || true
}

uninstall() {
    need_noctalia
    "$NOCTALIA" msg plugins disable "$PLUGIN_ID" 2>/dev/null || true
    rm -rf "$LOCAL_PLUGIN_DIR"
    echo "Removed the local Niri Workspaces plugin."
    echo "If it was added to a bar, remove that widget in Settings -> Bar."
}

install_local() {
    need_noctalia
    if [ ! -f "$HERE/niri-workspaces/widget.luau" ]; then
        echo "install.sh: run this from the repository root" >&2
        exit 1
    fi
    mkdir -p "$LOCAL_PLUGIN_DIR"
    cp -R "$HERE/niri-workspaces/." "$LOCAL_PLUGIN_DIR/"
    enable
    echo "Installed Niri Workspaces 1.0.1 in $LOCAL_PLUGIN_DIR"
    echo "Add it from Settings -> Bar -> Add widget."
}

install_source() {
    need_noctalia
    if "$NOCTALIA" msg plugins source add "$SOURCE_NAME" git "$REPO_URL" 2>/dev/null; then
        :
    else
        # A source with this name already exists; refresh it instead.
        "$NOCTALIA" msg plugins update "$SOURCE_NAME" 2>/dev/null || true
    fi
    enable
    echo "Installed Niri Workspaces from $REPO_URL"
    echo "Add it from Settings -> Bar -> Add widget."
}

case "${1:-}" in
    '') install_local ;;
    --source) install_source ;;
    --uninstall) uninstall ;;
    --help|-h) usage ;;
    *) usage >&2; exit 2 ;;
esac
