#!/bin/bash
# Start search backend using Docker Compose

set -e

cd "$(dirname "$0")/.."

echo "========================================="
echo "Starting OpenWebUI Search Backend"
echo "========================================="
echo ""

# Check if docker-compose or docker compose is available
if command -v docker-compose &> /dev/null; then
    DOCKER_COMPOSE="docker-compose"
elif docker compose version &> /dev/null; then
    DOCKER_COMPOSE="docker compose"
else
    echo "❌ ERROR: Neither docker-compose nor 'docker compose' is available"
    echo "   Please install Docker Compose"
    exit 1
fi

echo "Using: $DOCKER_COMPOSE"
echo ""

# Create data directory
mkdir -p data/meilisearch
echo "✓ Created data directory"

# Start services
echo ""
echo "Starting Meilisearch container..."
$DOCKER_COMPOSE up -d

echo ""
echo "Waiting for service to be ready..."
sleep 3

# Check if container is running
if docker ps | grep -q openwebui-meilisearch; then
    echo "✅ Container is running!"
    echo ""
    echo "Service details:"
    echo "  URL: http://localhost:7700"
    echo "  Master Key: your_secure_master_key_change_this"
    echo "  Dashboard: http://localhost:7700"
    echo ""
    echo "To view logs: $DOCKER_COMPOSE logs -f"
    echo "To stop: $DOCKER_COMPOSE down"
    echo ""
    
    # Run health check
    echo "Running health check..."
    sleep 2
    ../scripts/health-check.sh || true
else
    echo "❌ Container failed to start"
    echo "Check logs with: $DOCKER_COMPOSE logs"
    exit 1
fi
