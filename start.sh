#!/bin/bash
set -u
export PATH="/command:$PATH"
mkdir -p /run/s6/container_environment
id
ls -ln /var/lib/postgresql || true
sh /etc/s6-overlay/scripts/postgres-init.sh || exit 1
export DATABASE_URL="$(cat /run/s6/container_environment/DATABASE_URL)"
sh /etc/s6-overlay/s6-rc.d/postgres/run &
PG_PID=$!
for i in $(seq 1 120); do
  /usr/lib/postgresql/16/bin/pg_isready -q -h 127.0.0.1 -p 5432 && break
  sleep 0.5
done
/usr/lib/postgresql/16/bin/pg_isready -q -h 127.0.0.1 -p 5432 || exit 1
echo "starting computer"; ( sleep 30; sh -x /etc/s6-overlay/s6-rc.d/computer/run; echo "computer exited code=$?" >&2 ) &
COMPUTER_PID=$!
echo "starting engine"; ( sleep 5; sh /etc/s6-overlay/s6-rc.d/engine/run; echo "engine exited code=$?" >&2 ) &
ENGINE_PID=$!
echo "starting api"; ( sh /etc/s6-overlay/s6-rc.d/api/run; echo "api exited code=$?" >&2 ) &
API_PID=$!
stop_all() {
  kill -TERM "$API_PID" "$ENGINE_PID" "$COMPUTER_PID" 2>/dev/null || true
  s6-setuidgid postgres /usr/lib/postgresql/16/bin/pg_ctl -D /var/lib/postgresql/data -m fast -w stop 2>/dev/null || kill -TERM "$PG_PID" 2>/dev/null || true
}
trap 'stop_all; exit 0' TERM INT
while kill -0 "$PG_PID" 2>/dev/null && kill -0 "$COMPUTER_PID" 2>/dev/null && kill -0 "$ENGINE_PID" 2>/dev/null && kill -0 "$API_PID" 2>/dev/null; do
  sleep 2
done
echo "openbot-altare: a process exited; stopping all" >&2; sleep 5
stop_all
exit 1
