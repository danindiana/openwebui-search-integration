#!/bin/bash
# Test discovery mechanism

set -e

echo "Testing service discovery..."
echo ""

# Method 1: Static configuration
echo "1. Testing static configuration..."
if [ -f "../config/config.yml" ]; then
    echo "✓ Config file exists"
    # Parse config and test endpoint
    ENDPOINT=$(grep -A 5 "fallback_endpoints:" ../config/config.yml | grep "http" | head -1 | sed 's/.*- "\(.*\)"/\1/')
    if [ -n "$ENDPOINT" ]; then
        echo "   Found endpoint: $ENDPOINT"
        if curl -sf "$ENDPOINT/health" > /dev/null 2>&1; then
            echo "   ✅ Endpoint is reachable"
        else
            echo "   ⚠️  Endpoint is not reachable"
        fi
    fi
else
    echo "⚠️  Config file not found"
fi
echo ""

# Method 2: DNS-based discovery
echo "2. Testing DNS discovery..."
if command -v dig &> /dev/null; then
    # Try to resolve service DNS name
    SERVICE_DNS="search.local"
    echo "   Looking up $SERVICE_DNS..."
    if dig +short "$SERVICE_DNS" | grep -q '^[0-9]'; then
        echo "   ✓ DNS resolution successful"
        IP=$(dig +short "$SERVICE_DNS" | head -1)
        echo "   Resolved to: $IP"
    else
        echo "   ⚠️  DNS resolution failed (not configured)"
    fi
else
    echo "   ⚠️  dig command not available"
fi
echo ""

# Method 3: mDNS/Zeroconf discovery
echo "3. Testing mDNS discovery..."
if command -v avahi-browse &> /dev/null; then
    echo "   Searching for services..."
    timeout 3 avahi-browse -t _http._tcp 2>/dev/null | grep -i search || echo "   ⚠️  No search services found via mDNS"
else
    echo "   ⚠️  avahi-browse not available"
fi
echo ""

# Method 4: Check systemd service
echo "4. Checking systemd service status..."
if systemctl is-active --quiet search-backend.service 2>/dev/null; then
    echo "   ✅ search-backend.service is active"
else
    echo "   ⚠️  search-backend.service is not active (may not be installed yet)"
fi
echo ""

echo "Discovery test complete!"
