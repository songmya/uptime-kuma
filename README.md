# Uptime Kuma Git Persistence

This image extends `louislam/uptime-kuma:1` with Git-based backup and restore for `/app/data`.

GitHub is used as a remote backup target. Docker volumes are still recommended for runtime data because Uptime Kuma writes SQLite files locally while the container is running.

## Usage

Copy the example environment file and set your Git repository credentials:

```bash
cp .env.example .env
docker compose up -d --build
```

Open Uptime Kuma at `http://localhost:3001`.

## Environment Variables

- `GIT_REPO`: Git repository used to store backup data.
- `GIT_BRANCH`: Branch used for backup data, defaults to `main`.
- `GIT_USER_NAME`: Git commit author name.
- `GIT_USER_EMAIL`: Git commit author email.
- `SYNC_INTERVAL`: Cron expression for data sync, defaults to every 15 minutes.

## Docker Hub Build

The GitHub Actions workflow builds and pushes this image to Docker Hub on pushes to `main`, tags, and manual runs.

Configure these repository secrets in GitHub:

- `DOCKERHUB_USERNAME`
- `DOCKERHUB_TOKEN`

The workflow publishes:

- `<DOCKERHUB_USERNAME>/uptime-kuma:latest` on `main`
- `<DOCKERHUB_USERNAME>/uptime-kuma:<tag>` for Git tags
