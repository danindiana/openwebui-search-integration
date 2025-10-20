#!/bin/bash
# Comprehensive Stack Test Suite

set -e

echo "╔════════════════════════════════════════════════════════╗"
echo "║  OpenWebUI Search Integration - Stack Test Suite      ║"
echo "╚════════════════════════════════════════════════════════╝"
echo ""

MASTER_KEY="${MEILI_MASTER_KEY:-your_secure_master_key_change_this}"
BASE_URL="${MEILI_URL:-http://localhost:7700}"
PASSED=0
FAILED=0

# Helper functions
pass() {
    echo "   ✅ $1"
    PASSED=$((PASSED + 1))
}

fail() {
    echo "   ❌ $1"
    FAILED=$((FAILED + 1))
}

warn() {
    echo "   ⚠️  $1"
}

# Test 1: Docker Container Status
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "TEST 1: Docker Container Status"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

if docker ps --filter name=openwebui-meilisearch --format '{{.Status}}' | grep -q 'Up'; then
    STATUS=$(docker ps --filter name=openwebui-meilisearch --format '{{.Status}}')
    pass "Container is running: $STATUS"
else
    fail "Container is not running"
fi

# Test 2: Network Connectivity
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "TEST 2: Network Connectivity"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

if nc -z localhost 7700 2>/dev/null; then
    pass "Port 7700 is accessible"
else
    fail "Cannot connect to port 7700"
fi

# Test 3: Health Endpoint
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "TEST 3: Health Endpoint"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" "$BASE_URL/health")
if [ "$HTTP_CODE" = "200" ] || [ "$HTTP_CODE" = "204" ]; then
    pass "Health endpoint responding (HTTP $HTTP_CODE)"
else
    fail "Health endpoint failed (HTTP $HTTP_CODE)"
fi

# Test 4: Authentication
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "TEST 4: Authentication"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

VERSION=$(curl -sf -H "Authorization: Bearer $MASTER_KEY" "$BASE_URL/version" | grep -o '"pkgVersion":"[^"]*"' | cut -d'"' -f4)
if [ -n "$VERSION" ]; then
    pass "Authentication successful (Meilisearch v$VERSION)"
else
    fail "Authentication failed - check master key"
fi

# Test 5: Index Creation
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "TEST 5: Index Management"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

TEST_INDEX="stack_test_$(date +%s)"
CREATE_RESP=$(curl -sf -X POST "$BASE_URL/indexes" \
  -H 'Content-Type: application/json' \
  -H "Authorization: Bearer $MASTER_KEY" \
  --data-binary "{\"uid\": \"$TEST_INDEX\", \"primaryKey\": \"id\"}")

if echo "$CREATE_RESP" | grep -q '"taskUid"'; then
    pass "Index creation queued"
else
    fail "Index creation failed"
fi

sleep 2

# Test 6: Document Indexing
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "TEST 6: Document Indexing"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

DOC_RESP=$(curl -sf -X POST "$BASE_URL/indexes/$TEST_INDEX/documents" \
  -H 'Content-Type: application/json' \
  -H "Authorization: Bearer $MASTER_KEY" \
  --data-binary '[
    {"id": 1, "title": "Stack Test Document", "content": "Testing the full stack integration"},
    {"id": 2, "title": "Second Test", "content": "Another document for comprehensive testing"},
    {"id": 3, "title": "Performance Test", "content": "Testing search performance and relevance"}
  ]')

if echo "$DOC_RESP" | grep -q '"taskUid"'; then
    TASK_ID=$(echo "$DOC_RESP" | grep -o '"taskUid":[0-9]*' | cut -d':' -f2)
    pass "Documents queued for indexing (Task $TASK_ID)"
else
    fail "Document indexing failed"
fi

echo "   Waiting for indexing to complete..."
sleep 4

# Test 7: Search Functionality
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "TEST 7: Search Functionality"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# Test 7a: Basic search
SEARCH_RESP=$(curl -sf -X POST "$BASE_URL/indexes/$TEST_INDEX/search" \
  -H 'Content-Type: application/json' \
  -H "Authorization: Bearer $MASTER_KEY" \
  --data-binary '{"q": "stack"}')

HITS=$(echo "$SEARCH_RESP" | python3 -c "import sys, json; print(json.load(sys.stdin)['nbHits'])" 2>/dev/null || echo "0")
if [ "$HITS" -gt 0 ]; then
    pass "Search query returned $HITS result(s)"
else
    fail "Search returned no results"
fi

# Test 7b: Relevance
echo ""
echo "   Testing search relevance..."
TOP_RESULT=$(echo "$SEARCH_RESP" | python3 -c "import sys, json; hits=json.load(sys.stdin)['hits']; print(hits[0]['title'] if hits else '')" 2>/dev/null)
if [ "$TOP_RESULT" = "Stack Test Document" ]; then
    pass "Search relevance correct (top result: '$TOP_RESULT')"
else
    warn "Top result: '$TOP_RESULT' (may vary)"
fi

# Test 7c: Empty search
EMPTY_SEARCH=$(curl -sf -X POST "$BASE_URL/indexes/$TEST_INDEX/search" \
  -H 'Content-Type: application/json' \
  -H "Authorization: Bearer $MASTER_KEY" \
  --data-binary '{"q": ""}')

EMPTY_HITS=$(echo "$EMPTY_SEARCH" | python3 -c "import sys, json; print(json.load(sys.stdin)['nbHits'])" 2>/dev/null || echo "0")
if [ "$EMPTY_HITS" -eq 3 ]; then
    pass "Empty search returns all documents ($EMPTY_HITS docs)"
else
    warn "Empty search returned $EMPTY_HITS documents (expected 3)"
fi

# Test 8: Performance
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "TEST 8: Performance"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

RESPONSE_TIME=$(curl -sf -o /dev/null -w "%{time_total}" -X POST "$BASE_URL/indexes/$TEST_INDEX/search" \
  -H 'Content-Type: application/json' \
  -H "Authorization: Bearer $MASTER_KEY" \
  --data-binary '{"q": "test"}')

echo "   Response time: ${RESPONSE_TIME}s"
if (( $(echo "$RESPONSE_TIME < 0.1" | bc -l) )); then
    pass "Response time excellent (< 100ms)"
elif (( $(echo "$RESPONSE_TIME < 0.5" | bc -l) )); then
    pass "Response time good (< 500ms)"
else
    warn "Response time: ${RESPONSE_TIME}s (consider optimization)"
fi

# Test 9: Durability
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "TEST 9: Durability Configuration"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# Check restart policy
RESTART_POLICY=$(docker inspect openwebui-meilisearch --format '{{.HostConfig.RestartPolicy.Name}}')
if [ "$RESTART_POLICY" = "unless-stopped" ]; then
    pass "Restart policy configured: $RESTART_POLICY"
else
    warn "Restart policy: $RESTART_POLICY"
fi

# Check volume mount
VOLUME=$(docker inspect openwebui-meilisearch --format '{{range .Mounts}}{{.Source}}{{end}}' | grep -o '/.*data/meilisearch' || echo "")
if [ -n "$VOLUME" ] && [ -d "$VOLUME" ]; then
    pass "Data volume mounted: $VOLUME"
else
    warn "Data volume not found or not mounted"
fi

# Test 10: Cleanup
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "TEST 10: Cleanup"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# Delete test index
DEL_RESP=$(curl -sf -X DELETE "$BASE_URL/indexes/$TEST_INDEX" \
  -H "Authorization: Bearer $MASTER_KEY")
if echo "$DEL_RESP" | grep -q '"taskUid"'; then
    pass "Test index cleanup successful"
else
    warn "Test index cleanup may have failed"
fi

# Summary
echo ""
echo "╔════════════════════════════════════════════════════════╗"
echo "║                    TEST SUMMARY                        ║"
echo "╚════════════════════════════════════════════════════════╝"
echo ""
echo "   ✅ Passed: $PASSED"
echo "   ❌ Failed: $FAILED"
echo ""

if [ $FAILED -eq 0 ]; then
    echo "   🎉 ALL TESTS PASSED! Stack is fully operational."
    echo ""
    echo "   Ready for production use!"
    echo "   Next steps:"
    echo "   1. Change master key in docker-compose.yml"
    echo "   2. Run: ./setup-openwebui-integration.sh"
    echo "   3. Configure OpenWebUI to use http://localhost:7700"
    exit 0
else
    echo "   ⚠️  Some tests failed. Review the output above."
    exit 1
fi
