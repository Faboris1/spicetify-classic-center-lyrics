#!/usr/bin/env bash
set -euo pipefail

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
      echo "[ERR] Unknown option: $arg" >&2
      exit 1
      ;;
  esac
done

ensure_spicetify() {
  if command -v spicetify >/dev/null 2>&1; then
    return 0
  fi
  if [ -x "$HOME/.spicetify/spicetify" ]; then
    export PATH="$HOME/.spicetify:$PATH"
    return 0
  fi

  echo "[!] Spicetify CLI is not installed."
  printf "Install official Spicetify CLI now? [Y/n]: "
  read -r reply || reply="y"
  case "${reply:-y}" in
    [Yy]*|"")
      curl -fsSL https://raw.githubusercontent.com/spicetify/cli/main/install.sh | sh
      export PATH="$HOME/.spicetify:$PATH"
      ;;
    *)
      echo "[ERR] Spicetify CLI is required." >&2
      exit 1
      ;;
  esac
}

get_extensions_dir() {
  local userdata
  userdata="$(spicetify path userdata 2>/dev/null | head -n 1 || true)"
  if [ -n "$userdata" ]; then
    echo "$userdata/Extensions"
  else
    echo "${XDG_CONFIG_HOME:-$HOME/.config}/spicetify/Extensions"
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
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd || echo "")"
    if [ "$LOCAL_MODE" -eq 1 ] && [ -n "$SCRIPT_DIR" ] && [ -f "$SCRIPT_DIR/../$EXT_FILE" ]; then
      cp "$SCRIPT_DIR/../$EXT_FILE" "$TARGET_PATH"
    else
      curl -fsSL "$REPO_RAW_BASE/$EXT_FILE" -o "$TARGET_PATH"
    fi
    spicetify config extensions "$EXT_FILE"
    apply_spicetify
    echo "[OK] Classic Center Lyrics installed to $TARGET_PATH"
    ;;
  reapply)
    apply_spicetify force-backup
    echo "[OK] Re-applied Spicetify patch."
    ;;
  uninstall)
    spicetify config extensions "${EXT_FILE}-"
    rm -f "$TARGET_PATH"
    apply_spicetify
    echo "[OK] Classic Center Lyrics uninstalled."
    ;;
esac
