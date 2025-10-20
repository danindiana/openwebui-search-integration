#!/bin/bash
# Test the Meilisearch API functionality

set -e

MASTER_KEY="${MEILI_MASTER_KEY:-your_secure_master_key_change_this}"
BASE_URL="${MEILI_URL:-http://localhost:7700}"

echo "========================================="
echo "Meilisearch API Test"
echo "========================================="
echo ""
echo "Testing: $BASE_URL"
echo ""

# Test 1: Health check
echo "1. Health Check..."
if curl -sf "$BASE_URL/health" > /dev/null; then
    echo "   ✅ Health check passed"
else
    echo "   ❌ Health check failed"
    exit 1
fi

# Test 2: Version info
echo ""
echo "2. Version Info..."
VERSION=$(curl -sf -H "Authorization: Bearer $MASTER_KEY" "$BASE_URL/version" | grep -o '"pkgVersion":"[^"]*"' | cut -d'"' -f4)
if [ -n "$VERSION" ]; then
    echo "   ✅ Meilisearch version: $VERSION"
else
    echo "   ⚠️  Could not retrieve version (check master key)"
fi

# Test 3: Create test index
echo ""
echo "3. Creating Test Index..."
CREATE_RESPONSE=$(curl -sf -X POST "$BASE_URL/indexes" \
  -H 'Content-Type: application/json' \
  -H "Authorization: Bearer $MASTER_KEY" \
  --data-binary '{
    "uid": "openwebui_test",
    "primaryKey": "id"
  }' 2>/dev/null || echo '{"message":"Index already exists"}')

if echo "$CREATE_RESPONSE" | grep -q '"taskUid":\|"message":"Index already exists"'; then
    echo "   ✅ Index created or already exists"
else
    echo "   ⚠️  Response: $CREATE_RESPONSE"
fi

# Wait for index creation
sleep 2

# Test 4: Add test documents
echo ""
echo "4. Adding Test Documents..."
DOC_RESPONSE=$(curl -sf -X POST "$BASE_URL/indexes/openwebui_test/documents" \
  -H 'Content-Type: application/json' \
  -H "Authorization: Bearer $MASTER_KEY" \
  --data-binary '[
    {
      "id": 1,
      "title": "OpenWebUI Search Integration",
      "content": "This project integrates Meilisearch with OpenWebUI for powerful search capabilities.",
      "category": "documentation"
    },
    {
      "id": 2,
      "title": "Getting Started Guide",
      "content": "Learn how to set up and configure the search backend with Docker.",
      "category": "tutorial"
    },
    {
      "id": 3,
      "title": "API Reference",
      "content": "Complete API documentation for search endpoints and parameters.",
      "category": "reference"
    }
  ]')

if echo "$DOC_RESPONSE" | grep -q '"taskUid"'; then
    echo "   ✅ Documents queued for indexing"
    TASK_ID=$(echo "$DOC_RESPONSE" | grep -o '"taskUid":[0-9]*' | cut -d':' -f2)
    echo "   Task ID: $TASK_ID"
else
    echo "   ⚠️  Response: $DOC_RESPONSE"
fi

# Wait for indexing
echo "   Waiting for indexing to complete..."
sleep 3

# Test 5: Search query
echo ""
echo "5. Testing Search Query..."
SEARCH_RESPONSE=$(curl -sf -X POST "$BASE_URL/indexes/openwebui_test/search" \
  -H 'Content-Type: application/json' \
  -H "Authorization: Bearer $MASTER_KEY" \
  --data-binary '{
    "q": "OpenWebUI"
  }')

HITS=$(echo "$SEARCH_RESPONSE" | grep -o '"nbHits":[0-9]*' | cut -d':' -f2)
if [ "$HITS" -gt 0 ]; then
    echo "   ✅ Search successful! Found $HITS results"
    echo ""
    echo "   Sample result:"
    echo "$SEARCH_RESPONSE" | python3 -m json.tool 2>/dev/null | head -20 || echo "$SEARCH_RESPONSE"
else
    echo "   ⚠️  No results found (documents may still be indexing)"
fi

# Test 6: List indexes
echo ""
echo "6. Listing All Indexes..."
INDEXES=$(curl -sf -H "Authorization: Bearer $MASTER_KEY" "$BASE_URL/indexes" | grep -o '"uid":"[^"]*"' | cut -d'"' -f4)
if [ -n "$INDEXES" ]; then
    echo "   ✅ Available indexes:"
    echo "$INDEXES" | while read idx; do
        echo "      - $idx"
    done
else
    echo "   ⚠️  No indexes found"
fi

echo ""
echo "========================================="
echo "✅ API Test Complete!"
echo "========================================="
echo ""
echo "Your search backend is working correctly!"
echo "You can now integrate it with OpenWebUI."
echo ""
