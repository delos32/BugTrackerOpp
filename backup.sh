#!/bin/sh
set -eu
umask 077

if [ "${1:-}" = schedule ]; then
    while true; do
        if sh /backup.sh; then
            sleep 21600
        else
            echo "Backup failed, retrying in 5 minutes" >&2
            sleep 300
        fi
    done
fi

export PGCONNECT_TIMEOUT=15
stamp=$(date -u +%Y%m%dT%H%M%SZ)
archive=$(mktemp "/backups/bugtracker-$stamp-XXXXXX")
trap 'rm -f "$archive"' EXIT

pg_dump --no-password --format=custom --file="$archive"
pg_restore --file=/dev/null "$archive"
mv "$archive" "$archive.dump"
echo "Backup complete: $archive.dump"

find /backups -maxdepth 1 -type f -name 'bugtracker-*.dump' -mtime +13 -delete
