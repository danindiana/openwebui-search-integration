#!/bin/bash
# Stop search backend Docker containers

cd "$(dirname "$0")/.."

echo "Stopping OpenWebUI Search Backend..."

# Check if docker-compose or docker compose is available
if command -v docker-compose &> /dev/null; then
    docker-compose down
elif docker compose version &> /dev/null; then
    docker compose down
else
    echo "❌ ERROR: Neither docker-compose nor 'docker compose' is available"
    exit 1
fi

echo "✅ Services stopped"
