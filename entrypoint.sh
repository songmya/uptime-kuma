#!/usr/bin/env bash
set -euo pipefail

DATA_DIR="${DATA_DIR:-/app/data}"
REPO_DIR="${REPO_DIR:-/app/data-repo}"

: "${GIT_REPO:?GIT_REPO is required, for example https://<token>@github.com/user/repo.git}"
: "${GIT_BRANCH:=main}"
: "${GIT_USER_NAME:=uptime-kuma-bot}"
: "${GIT_USER_EMAIL:=uptime-kuma-bot@example.com}"
: "${SYNC_INTERVAL:=*/15 * * * *}"

git config --global user.name "$GIT_USER_NAME"
git config --global user.email "$GIT_USER_EMAIL"
git config --global --add safe.directory "$REPO_DIR"

mkdir -p "$DATA_DIR" "$REPO_DIR"

if [ ! -d "$REPO_DIR/.git" ]; then
    rm -rf "${REPO_DIR:?}"/*
    echo "[init] cloning $GIT_REPO#$GIT_BRANCH"
    if ! git clone --branch "$GIT_BRANCH" "$GIT_REPO" "$REPO_DIR"; then
        echo "[init] branch does not exist, initializing an empty repository"
        git init -b "$GIT_BRANCH" "$REPO_DIR"
        git -C "$REPO_DIR" remote add origin "$GIT_REPO"
    fi
fi

if find "$REPO_DIR" -mindepth 1 -maxdepth 1 ! -name .git | grep -q .; then
    echo "[init] restoring data from git repository"
    rsync -a --exclude='.git' "$REPO_DIR"/ "$DATA_DIR"/
fi

echo "$SYNC_INTERVAL root /usr/local/bin/sync.sh >> /var/log/uptime-kuma-sync.log 2>&1" > /etc/cron.d/uptime-kuma-sync
chmod 0644 /etc/cron.d/uptime-kuma-sync
crontab /etc/cron.d/uptime-kuma-sync
service cron start

shutdown() {
    echo "[stop] syncing data before shutdown"
    /usr/local/bin/sync.sh || true
    if [ -n "${KUMA_PID:-}" ]; then
        kill -TERM "$KUMA_PID" 2>/dev/null || true
        wait "$KUMA_PID" 2>/dev/null || true
    fi
}

trap shutdown SIGTERM SIGINT

echo "[boot] starting Uptime Kuma"
node server/server.js &
KUMA_PID=$!
wait "$KUMA_PID"
