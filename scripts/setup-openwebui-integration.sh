#!/bin/bash
# Configure OpenWebUI to use the search backend

set -e

echo "========================================="
echo "OpenWebUI Search Integration Setup"
echo "========================================="
echo ""

# Configuration
SEARCH_URL="${SEARCH_URL:-http://localhost:7700}"
MASTER_KEY="${MEILI_MASTER_KEY:-your_secure_master_key_change_this}"

echo "Search Backend: $SEARCH_URL"
echo ""

# Check if OpenWebUI is installed
echo "Checking for OpenWebUI installation..."
if command -v open-webui &> /dev/null; then
    echo "✅ OpenWebUI found: $(which open-webui)"
elif [ -d "$HOME/.local/share/open-webui" ]; then
    echo "✅ OpenWebUI data directory found: $HOME/.local/share/open-webui"
elif docker ps | grep -q open-webui; then
    echo "✅ OpenWebUI running in Docker"
    OPENWEBUI_DOCKER=true
else
    echo "⚠️  OpenWebUI not detected"
    echo ""
    echo "Please specify your OpenWebUI installation:"
    echo "1. Docker container"
    echo "2. Local installation"
    echo "3. Custom path"
    read -p "Choice (1-3): " INSTALL_TYPE
fi

echo ""
echo "========================================="
echo "Integration Options"
echo "========================================="
echo ""

echo "To integrate with OpenWebUI, you need to:"
echo ""
echo "1. **Environment Variables (Docker)**"
echo "   Add to your docker-compose.yml or docker run:"
echo ""
echo "   environment:"
echo "     - ENABLE_RAG_WEB_SEARCH=true"
echo "     - RAG_WEB_SEARCH_ENGINE=searxng"
echo "     - SEARXNG_QUERY_URL=${SEARCH_URL}/indexes/openwebui_data/search"
echo "     - RAG_WEB_SEARCH_RESULT_COUNT=10"
echo ""

echo "2. **OpenWebUI Admin Settings**"
echo "   - Navigate to: Admin Panel → Settings → Documents"
echo "   - Enable 'Web Search'"
echo "   - Set Search Engine: Custom"
echo "   - Search API URL: ${SEARCH_URL}/indexes/openwebui_data/search"
echo "   - API Key: ${MASTER_KEY}"
echo ""

echo "3. **Create OpenWebUI Index**"
read -p "   Create 'openwebui_data' index now? (y/n) [y]: " CREATE_INDEX
CREATE_INDEX=${CREATE_INDEX:-y}

if [ "$CREATE_INDEX" = "y" ]; then
    echo ""
    echo "   Creating index..."
    curl -sf -X POST "${SEARCH_URL}/indexes" \
      -H 'Content-Type: application/json' \
      -H "Authorization: Bearer ${MASTER_KEY}" \
      --data-binary '{
        "uid": "openwebui_data",
        "primaryKey": "id"
      }' > /dev/null 2>&1 && echo "   ✅ Index created" || echo "   ℹ️  Index may already exist"
fi

echo ""
echo "4. **Auto-Discovery Configuration**"
echo "   Create systemd service for automatic startup:"
echo ""
echo "   sudo systemctl enable docker  # Enable Docker at boot"
echo ""
echo "   Or use docker-compose with restart policy (already configured)"
echo ""

echo "========================================="
echo "Test Your Integration"
echo "========================================="
echo ""

echo "Run this command to test the search endpoint:"
echo ""
echo "curl -X POST '${SEARCH_URL}/indexes/openwebui_data/search' \\"
echo "  -H 'Content-Type: application/json' \\"
echo "  -H 'Authorization: Bearer ${MASTER_KEY}' \\"
echo "  --data-binary '{\"q\": \"test\"}'"
echo ""

echo "========================================="
echo "Next Steps"
echo "========================================="
echo ""
echo "1. Index your OpenWebUI data"
echo "2. Configure OpenWebUI to use the search endpoint"
echo "3. Test search functionality from OpenWebUI interface"
echo "4. Set up monitoring and backups"
echo ""

# Create a sample configuration file
cat > ../config/openwebui-integration.env << EOF
# OpenWebUI Search Integration Configuration
# Source this file or add to your OpenWebUI environment

# Search Backend
ENABLE_RAG_WEB_SEARCH=true
RAG_WEB_SEARCH_ENGINE=meilisearch
MEILISEARCH_URL=${SEARCH_URL}
MEILISEARCH_API_KEY=${MASTER_KEY}
MEILISEARCH_INDEX=openwebui_data

# Search Configuration
RAG_WEB_SEARCH_RESULT_COUNT=10
RAG_WEB_SEARCH_CONCURRENT_REQUESTS=10

# Connection settings
SEARCH_TIMEOUT=30
SEARCH_RETRY_COUNT=3
EOF

echo "✅ Configuration file created: config/openwebui-integration.env"
echo ""
