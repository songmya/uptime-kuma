#!/usr/bin/env bash
set -euo pipefail

DATA_DIR="${DATA_DIR:-/app/data}"
REPO_DIR="${REPO_DIR:-/app/data-repo}"
GIT_BRANCH="${GIT_BRANCH:-main}"

mkdir -p "$DATA_DIR" "$REPO_DIR"

cd "$REPO_DIR"

if [ ! -d .git ]; then
    echo "[$(date -Iseconds)] repository is not initialized, skipping sync"
    exit 0
fi

git fetch origin "$GIT_BRANCH" || true
git pull --rebase origin "$GIT_BRANCH" || true

rsync -a --delete --exclude='.git' "$DATA_DIR"/ "$REPO_DIR"/

if [ -f "$DATA_DIR/kuma.db" ]; then
    sqlite3 "$DATA_DIR/kuma.db" ".backup '$REPO_DIR/kuma.db'"
fi

if git diff --quiet && git diff --cached --quiet; then
    echo "[$(date -Iseconds)] no changes to sync"
    exit 0
fi

git add -A
git commit -m "auto: sync uptime-kuma data $(date -Iseconds)"
git push origin "$GIT_BRANCH"

echo "[$(date -Iseconds)] synced data to $GIT_BRANCH"
