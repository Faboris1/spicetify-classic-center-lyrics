#!/bin/sh
set -eu

REPO_RAW_BASE="https://raw.githubusercontent.com/Faboris1/spicetify-classic-center-lyrics/main"
EXT_FILE="classicCenterLyrics.js"

ACTION="install"
LOCAL_MODE=0

for arg in "$@"; do
  case "$arg" in
    --uninstall) ACTION="uninstall" ;;
    --reapply)   ACTION="reapply" ;;
    --local)     LOCAL_MODE=1 ;;
    -h|--help)
      cat <<'EOF'
Spotify Classic Center Lyrics - Installer (macOS / Linux)

Usage:
  install.sh               Install or update Classic Center Lyrics
  install.sh --local       Install from the local repository clone
  install.sh --reapply     Run 'spicetify backup apply' after a Spotify update
  install.sh --uninstall   Remove the extension and restore default Spotify
EOF
      exit 0
      ;;
    *)
      printf '[ERR] Unknown option: %s\n' "$arg" >&2
      exit 1
      ;;
  esac
done

ensure_spicetify() {
  if command -v spicetify >/dev/null 2>&1; then
    return 0
  fi
  if [ -x "$HOME/.spicetify/spicetify" ]; then
    PATH="$HOME/.spicetify:$PATH"
    export PATH
    return 0
  fi

  printf '[!] Spicetify CLI is not installed.\n'
  printf 'Install official Spicetify CLI now? [Y/n]: '
  if [ -r /dev/tty ]; then
    read -r reply </dev/tty || reply="y"
  else
    reply="y"
  fi

  case "${reply:-y}" in
    [Yy]*|"")
      curl -fsSL https://raw.githubusercontent.com/spicetify/cli/main/install.sh | sh
      PATH="$HOME/.spicetify:$PATH"
      export PATH
      ;;
    *)
      printf '[ERR] Spicetify CLI is required.\n' >&2
      exit 1
      ;;
  esac
}

get_extensions_dir() {
  userdata="$(spicetify path userdata 2>/dev/null | head -n 1 || true)"
  if [ -n "$userdata" ]; then
    printf '%s/Extensions\n' "$userdata"
  else
    printf '%s/spicetify/Extensions\n' "${XDG_CONFIG_HOME:-$HOME/.config}"
  fi
}

apply_spicetify() {
  if [ "${1:-}" = "force-backup" ]; then
    spicetify backup apply
  else
    spicetify apply || spicetify backup apply
  fi
}

ensure_spicetify
EXT_DIR="$(get_extensions_dir)"
mkdir -p "$EXT_DIR"
TARGET_PATH="$EXT_DIR/$EXT_FILE"

case "$ACTION" in
  install)
    SCRIPT_DIR="$(CDPATH='' cd -- "$(dirname -- "$0")" 2>/dev/null && pwd || printf '')"
    if [ "$LOCAL_MODE" -eq 1 ] && [ -n "$SCRIPT_DIR" ] && [ -f "$SCRIPT_DIR/../$EXT_FILE" ]; then
      cp "$SCRIPT_DIR/../$EXT_FILE" "$TARGET_PATH"
    else
      curl -fsSL "$REPO_RAW_BASE/$EXT_FILE" -o "$TARGET_PATH"
    fi
    spicetify config extensions "$EXT_FILE"
    apply_spicetify
    printf '[OK] Classic Center Lyrics installed to %s\n' "$TARGET_PATH"
    ;;
  reapply)
    apply_spicetify force-backup
    printf '[OK] Re-applied Spicetify patch.\n'
    ;;
  uninstall)
    spicetify config extensions "${EXT_FILE}-"
    rm -f "$TARGET_PATH"
    apply_spicetify
    printf '[OK] Classic Center Lyrics uninstalled.\n'
    ;;
esac
