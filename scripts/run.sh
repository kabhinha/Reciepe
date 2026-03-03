#!/bin/sh
set -e

echo "Waiting for Postgres..."
until pg_isready -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" -d "$DB_NAME" > /dev/null 2>&1; do
  sleep 1
done

echo "Postgres is up ✅"

python manage.py migrate

if [ "$DEV" = "true" ]; then
  echo "Running Django DEV server (auto reload) 🚀"
  python manage.py runserver 0.0.0.0:8000
else
  echo "Running Gunicorn (PROD mode)"
  gunicorn core.wsgi:application --bind 0.0.0.0:8000
fi