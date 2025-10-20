#!/bin/bash
# Quick OpenWebUI Search Enabler

set -e

echo "╔══════════════════════════════════════════════════════════════╗"
echo "║        OpenWebUI Search Integration - Quick Setup           ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""

# Get master key
MASTER_KEY=$(grep MEILI_MASTER_KEY ../.env.secret | cut -d'=' -f2)

if [ -z "$MASTER_KEY" ]; then
    echo "❌ Could not find master key in .env.secret"
    exit 1
fi

echo "✅ Found Meilisearch master key"
echo ""

# Check if OpenWebUI is running
if docker ps | grep -q "openwebui\|open-webui"; then
    CONTAINER=$(docker ps --format '{{.Names}}' | grep -i "openwebui\|open-webui" | head -1)
    echo "✅ Found OpenWebUI container: $CONTAINER"
else
    echo "❌ OpenWebUI container not found"
    echo "   Start OpenWebUI first, then run this script"
    exit 1
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Setup Options"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "1. Create search index for OpenWebUI"
echo "2. Test search connection from OpenWebUI container"
echo "3. Show manual configuration instructions"
echo "4. All of the above"
echo ""
read -p "Choose an option (1-4): " CHOICE

case $CHOICE in
    1|4)
        echo ""
        echo "Creating 'openwebui_data' index..."
        curl -sf -X POST 'http://localhost:7700/indexes' \
          -H 'Content-Type: application/json' \
          -H "Authorization: Bearer $MASTER_KEY" \
          --data-binary '{
            "uid": "openwebui_data",
            "primaryKey": "id"
          }' > /dev/null 2>&1 && echo "✅ Index created" || echo "ℹ️  Index may already exist"
        
        # Add sample documents
        echo "Adding sample documents..."
        curl -sf -X POST 'http://localhost:7700/indexes/openwebui_data/documents' \
          -H 'Content-Type: application/json' \
          -H "Authorization: Bearer $MASTER_KEY" \
          --data-binary '[
            {
              "id": 1,
              "title": "OpenWebUI Search Test",
              "content": "This is a test document to verify search functionality is working.",
              "category": "test"
            },
            {
              "id": 2,
              "title": "Welcome to OpenWebUI Search",
              "content": "Your search backend is now integrated and ready to use!",
              "category": "welcome"
            }
          ]' > /dev/null 2>&1 && echo "✅ Sample documents added"
        
        if [ "$CHOICE" != "4" ]; then
            echo ""
            break
        fi
        ;;&
        
    2|4)
        echo ""
        echo "Testing connection from OpenWebUI container..."
        
        # Determine host IP from container perspective
        if docker exec $CONTAINER curl -sf http://172.17.0.1:7700/health > /dev/null 2>&1; then
            HOST_IP="172.17.0.1"
            echo "✅ Meilisearch reachable at http://172.17.0.1:7700"
        elif docker exec $CONTAINER curl -sf http://host.docker.internal:7700/health > /dev/null 2>&1; then
            HOST_IP="host.docker.internal"
            echo "✅ Meilisearch reachable at http://host.docker.internal:7700"
        else
            echo "❌ Cannot reach Meilisearch from OpenWebUI container"
            echo "   This might be a network configuration issue"
            HOST_IP="172.17.0.1"
        fi
        
        if [ "$CHOICE" != "4" ]; then
            echo ""
            break
        fi
        ;;&
        
    3|4)
        echo ""
        echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
        echo "Manual Configuration Instructions"
        echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
        echo ""
        echo "🌐 Open OpenWebUI in your browser"
        echo "   (Usually: http://localhost:3000)"
        echo ""
        echo "👤 Login as admin and go to:"
        echo "   Profile → Admin Panel → Settings → Documents/RAG"
        echo ""
        echo "⚙️  Configure these settings:"
        echo ""
        echo "   Enable Web Search: ✓ ON"
        echo "   Search Engine: Custom"
        echo "   Search API URL: http://${HOST_IP:-172.17.0.1}:7700/indexes/openwebui_data/search"
        echo "   API Key: $MASTER_KEY"
        echo "   Max Results: 5-10"
        echo ""
        echo "💾 Save and test with a search query in chat!"
        echo ""
        ;;
    *)
        echo "Invalid choice"
        exit 1
        ;;
esac

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Quick Test Command"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "Test search from command line:"
echo ""
echo "curl -X POST 'http://localhost:7700/indexes/openwebui_data/search' \\"
echo "  -H 'Content-Type: application/json' \\"
echo "  -H 'Authorization: Bearer $MASTER_KEY' \\"
echo "  --data-binary '{\"q\": \"test\"}'"
echo ""

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "✅ Setup complete!"
echo ""
echo "📖 Full documentation: docs/OPENWEBUI_INTEGRATION.md"
echo ""
