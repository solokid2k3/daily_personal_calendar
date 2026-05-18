#!/bin/bash
set -e

# Run the schema SQL on the database
psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" <<-EOSQL
    \i /docker-entrypoint-initdb.d/schema.sql
EOSQL

echo "✅ Database schema initialized successfully."
