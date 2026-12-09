#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail

REPO="$(cd "$(dirname "$0")" && pwd)"
HOME_DIR="$HOME"

sync_dir() {
    local source="$1"
    local destination="$2"

    if [[ ! -d "$HOME_DIR/$source" ]]; then
        echo "SKIP: $source does not exist"
        return
    fi

    mkdir -p "$REPO/$destination"

    echo "Syncing $source -> $destination"

    rsync -av \
        --exclude='__pycache__/' \
        --exclude='.git/' \
        --exclude='.venv/' \
        "$HOME_DIR/$source/" \
        "$REPO/$destination/"
}

sync_dir "~/.config/nvim" "config/nvim"
sync_dir "~/.vimrc" "vimrc"
sync_dir "~/.local/bin" "local/bin"

echo "Update complete."
