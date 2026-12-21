#!/usr/bin/env bash
set -euo pipefail

# Resolve absolute directory of this script regardless of cwd (works in bash and zsh)
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
TARGET="${SCRIPT_DIR}/bin/tomato.sh"
INSTALL_DIR="${INSTALL_DIR:-${HOME}/.local/bin}"
LINK_PATH="${INSTALL_DIR}/tomato"

if [[ ! -f "$TARGET" ]]; then
  echo "Error: target script not found at ${TARGET}" >&2
  exit 1
fi

if [[ ! -x "$TARGET" ]]; then
  chmod +x "$TARGET"
fi

mkdir -p "$INSTALL_DIR"
ln -sf "$TARGET" "$LINK_PATH"

echo "Installed: ${LINK_PATH} -> ${TARGET}"

case ":${PATH}:" in
  *":${INSTALL_DIR}:"*)
    echo "Ready! Run 'tomato' from any terminal."
    ;;
  *)
    echo "Note: ${INSTALL_DIR} is not currently on your PATH." >&2
    echo "Add it to your shell profile:" >&2
    echo "  export PATH=\"${INSTALL_DIR}:\$PATH\"" >&2
    ;;
esac
