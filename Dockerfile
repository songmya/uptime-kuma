FROM louislam/uptime-kuma:1

USER root

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        cron \
        git \
        openssh-client \
        rsync \
        sqlite3 \
        tini \
    && rm -rf /var/lib/apt/lists/*

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
COPY sync.sh /usr/local/bin/sync.sh

RUN chmod +x /usr/local/bin/entrypoint.sh /usr/local/bin/sync.sh

ENTRYPOINT ["/usr/bin/tini", "--", "/usr/local/bin/entrypoint.sh"]
