#!/usr/bin/env bash
set -euo pipefail

INCLUDE_ROUTER=false
if [[ "${1:-}" == "--with-router" ]]; then
  INCLUDE_ROUTER=true
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_BASE="${HOME}/.gemini/config/plugins"
mkdir -p "$TARGET_BASE"

install_plugin() {
  local src="$1"
  local name="$2"
  local dest="${TARGET_BASE}/${name}"
  rm -rf "$dest"
  cp -R "$src" "$dest"
  echo "[OK] Installed plugin '${name}' -> ${dest}"
}

install_plugin "${SCRIPT_DIR}/plugins/codex-bridge" "codex-bridge"

if [[ "$INCLUDE_ROUTER" == "true" ]]; then
  install_plugin "${SCRIPT_DIR}/examples/smart-model-router" "smart-model-router"
fi

echo ""
echo "Checking local Codex CLI..."
if command -v codex >/dev/null 2>&1; then
  codex --version
  codex login status || true
else
  echo "[WARN] 'codex' was not found in PATH. Install OpenAI Codex CLI and run 'codex login' before using codex-bridge." >&2
fi
