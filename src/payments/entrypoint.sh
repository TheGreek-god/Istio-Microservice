#!/bin/sh
set -e

db_host=$(echo "$DB_ENDPOINT" | cut -d: -f1)
db_port=$(echo "$DB_ENDPOINT" | cut -d: -f2)

echo "Waiting for $db_host:$db_port..."
while ! nc -z "$db_host" "$db_port"; do
  sleep 1
done
echo "$db_host:$db_port is ready!"
sleep 5

exec ./payments
