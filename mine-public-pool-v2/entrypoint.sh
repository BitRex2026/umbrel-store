#!/bin/sh
set -eu

# Umbrel bind-mounts its host data directory over the image's /data. The
# image's own ownership is therefore hidden. As root only for this bootstrap,
# make the mounted directory writable without changing any database contents.
if [ "$(id -u)" -eq 0 ]; then
    mkdir -p /data
    chown -R 10001:10001 /data
    chmod -R u+rwX /data

    # Verify access as the exact container user before starting the pool.
    if ! setpriv --reuid=10001 --regid=10001 --clear-groups test -w /data; then
        echo "public-pool: /data is not writable by UID/GID 10001" >&2
        exit 1
    fi

    # The pool itself must not run as root. setpriv is supplied by util-linux.
    exec setpriv --reuid=10001 --regid=10001 --clear-groups \
        /usr/local/bin/public-pool "$@"
fi

# Direct non-root runs (for example, a volume already owned by UID 10001)
# need no bootstrap and retain the upstream entrypoint behavior.
exec /usr/local/bin/public-pool "$@"
