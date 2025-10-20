#!/bin/bash
# Health check script for search backend

set -e

CONFIG_FILE="${1:-../config/config.yml}"
SEARCH_HOST="${SEARCH_HOST:-localhost}"
SEARCH_PORT="${SEARCH_PORT:-7700}"

echo "Checking search backend health..."
echo "Host: $SEARCH_HOST"
echo "Port: $SEARCH_PORT"
echo ""

# Check if service is listening
if ! nc -z "$SEARCH_HOST" "$SEARCH_PORT" 2>/dev/null; then
    echo "❌ ERROR: Search backend is not listening on $SEARCH_HOST:$SEARCH_PORT"
    exit 1
fi

echo "✓ Port $SEARCH_PORT is open"

# Check HTTP health endpoint
HEALTH_URL="http://$SEARCH_HOST:$SEARCH_PORT/health"
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" "$HEALTH_URL" 2>/dev/null || echo "000")

if [ "$HTTP_CODE" = "200" ] || [ "$HTTP_CODE" = "204" ]; then
    echo "✓ Health endpoint returned: $HTTP_CODE"
    echo ""
    echo "✅ Search backend is healthy!"
    exit 0
else
    echo "❌ ERROR: Health endpoint returned: $HTTP_CODE"
    echo "   Expected: 200 or 204"
    exit 1
fi
