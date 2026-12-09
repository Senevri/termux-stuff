#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail

REPO="$(cd "$(dirname "$0")" && pwd)"
HOME_DIR="$HOME"

sync_dir() {
local source="$1"
local destination="$2"

if [[ ! -e "$HOME_DIR/$source" ]]; then
    echo "SKIP: $source does not exist"
    return
fi

echo "Syncing $source -> $destination"

if [[ -d "$HOME_DIR/$source" ]]; then
    mkdir -p "$REPO/$destination"

    rsync -av \
        --exclude='__pycache__/' \
        --exclude='.git/' \
        --exclude='.venv/' \
        "$HOME_DIR/$source/" \
        "$REPO/$destination/"
else
    mkdir -p "$REPO/$(dirname "$destination")"

    rsync -av \
        "$HOME_DIR/$source" \
        "$REPO/$destination"
fi

}

sync_filtered() {
local source="$1"
local destination="$2"
local pattern="$3"

if [[ ! -d "$HOME_DIR/$source" ]]; then
    echo "SKIP: $source does not exist"
    return
fi

mkdir -p "$REPO/$destination"

echo "Syncing $source ($pattern) -> $destination"

rsync -av \
    --include="$pattern" \
    --exclude='*/' \
    --exclude='*' \
    "$HOME_DIR/$source/" \
    "$REPO/$destination/"

}

sync_dir ".config/nvim" "config/nvim"
sync_dir ".vim" "vim"
sync_dir ".vimrc" "vimrc"
sync_filtered ".local/bin" "local/bin" "*.sh"

echo "Update complete."
