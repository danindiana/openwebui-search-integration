# Enabling Web Search in OpenWebUI

## 🔍 Overview

This guide shows you how to integrate the Meilisearch backend with OpenWebUI to enable powerful search functionality.

---

## 📋 Prerequisites

- ✅ Meilisearch backend running (`http://localhost:7700`)
- ✅ OpenWebUI running in Docker
- ✅ Master key from `.env.secret`

---

## 🚀 Integration Methods

### Method 1: Environment Variables (Recommended)

This method configures OpenWebUI at the container level.

#### Step 1: Get Your Master Key

```bash
cd /home/smduck/programs/openwebui-search-integration_20251020_051251
cat .env.secret | grep MEILI_MASTER_KEY
```

#### Step 2: Stop OpenWebUI Container

```bash
docker stop openwebui-ollama
```

#### Step 3: Create Updated Docker Run Command

Create a script to restart OpenWebUI with search enabled:

```bash
#!/bin/bash
# restart-openwebui-with-search.sh

# Get the Meilisearch master key
MEILI_KEY=$(grep MEILI_MASTER_KEY /home/smduck/programs/openwebui-search-integration_20251020_051251/.env.secret | cut -d'=' -f2)

# Stop existing container
docker stop openwebui-ollama

# Remove old container
docker rm openwebui-ollama

# Start with search configuration
docker run -d \
  --name openwebui-ollama \
  --network bridge \
  -p 3000:8080 \
  -e ENABLE_RAG_WEB_SEARCH=true \
  -e RAG_WEB_SEARCH_ENGINE=searxng \
  -e SEARXNG_QUERY_URL=http://172.17.0.1:7700 \
  -e RAG_WEB_SEARCH_RESULT_COUNT=5 \
  -e ENABLE_RAG_LOCAL_WEB_FETCH=true \
  -v open-webui:/app/backend/data \
  --restart unless-stopped \
  ghcr.io/open-webui/open-webui:main
```

---

### Method 2: OpenWebUI Admin Panel (Easier)

This method uses the OpenWebUI web interface.

#### Step 1: Access OpenWebUI Admin Panel

1. Open OpenWebUI in your browser (usually `http://localhost:3000`)
2. Login as an admin user
3. Click on your profile → **Admin Panel**

#### Step 2: Navigate to Settings

1. In Admin Panel, go to **Settings**
2. Click on **Documents** or **RAG** section

#### Step 3: Configure Search

Look for these settings:

- **Enable Web Search**: Toggle ON
- **Search Engine**: Select "Custom" or "SearXNG"
- **Search API URL**: `http://172.17.0.1:7700`
  - Note: `172.17.0.1` is typically the host IP from inside Docker
- **API Key/Token**: Paste your Meilisearch master key
- **Max Results**: 5-10 (adjust as needed)

#### Step 4: Save and Test

Click **Save** and try a search query in a chat.

---

### Method 3: Docker Compose Integration

If you want both services in one docker-compose setup:

#### Step 1: Create Combined Docker Compose

```yaml
version: '3.8'

services:
  meilisearch:
    image: getmeili/meilisearch:v1.5
    container_name: openwebui-meilisearch
    ports:
      - "7700:7700"
    environment:
      - MEILI_MASTER_KEY=${MEILI_MASTER_KEY}
      - MEILI_ENV=production
      - MEILI_HTTP_ADDR=0.0.0.0:7700
    volumes:
      - ./data/meilisearch:/meili_data
    restart: unless-stopped
    networks:
      - openwebui-network

  open-webui:
    image: ghcr.io/open-webui/open-webui:main
    container_name: openwebui-with-search
    ports:
      - "3000:8080"
    environment:
      - ENABLE_RAG_WEB_SEARCH=true
      - RAG_WEB_SEARCH_ENGINE=searxng
      - SEARXNG_QUERY_URL=http://meilisearch:7700
      - RAG_WEB_SEARCH_RESULT_COUNT=5
      - ENABLE_RAG_LOCAL_WEB_FETCH=true
    volumes:
      - open-webui-data:/app/backend/data
    depends_on:
      - meilisearch
    restart: unless-stopped
    networks:
      - openwebui-network

networks:
  openwebui-network:
    driver: bridge

volumes:
  open-webui-data:
```

---

## 🔧 Configuration Options

### Key Environment Variables

```bash
# Enable web search
ENABLE_RAG_WEB_SEARCH=true

# Search engine type
RAG_WEB_SEARCH_ENGINE=searxng  # or 'google', 'duckduckgo', 'custom'

# Meilisearch endpoint (adjust based on your network)
SEARXNG_QUERY_URL=http://localhost:7700  # or http://172.17.0.1:7700

# Number of search results
RAG_WEB_SEARCH_RESULT_COUNT=5

# Enable local web fetching
ENABLE_RAG_LOCAL_WEB_FETCH=true

# Concurrent requests
RAG_WEB_SEARCH_CONCURRENT_REQUESTS=10
```

### Network Considerations

From inside Docker container to host:
- **Linux**: `http://172.17.0.1:7700` or `http://host.docker.internal:7700`
- **macOS/Windows**: `http://host.docker.internal:7700`
- **Same Docker network**: `http://meilisearch:7700`

---

## 🧪 Testing Your Integration

### Step 1: Create a Test Index

```bash
cd /home/smduck/programs/openwebui-search-integration_20251020_051251

# Create an index for web content
curl -X POST 'http://localhost:7700/indexes' \
  -H 'Content-Type: application/json' \
  -H 'Authorization: Bearer YOUR_MASTER_KEY' \
  --data-binary '{
    "uid": "web_content",
    "primaryKey": "id"
  }'
```

### Step 2: Add Sample Documents

```bash
curl -X POST 'http://localhost:7700/indexes/web_content/documents' \
  -H 'Content-Type: application/json' \
  -H 'Authorization: Bearer YOUR_MASTER_KEY' \
  --data-binary '[
    {
      "id": 1,
      "title": "OpenWebUI Documentation",
      "content": "OpenWebUI is an extensible, feature-rich web interface for local LLMs.",
      "url": "https://docs.openwebui.com",
      "category": "documentation"
    },
    {
      "id": 2,
      "title": "Meilisearch Guide",
      "content": "Meilisearch is a lightning-fast search engine with excellent relevance.",
      "url": "https://docs.meilisearch.com",
      "category": "documentation"
    }
  ]'
```

### Step 3: Test Search from OpenWebUI

1. Open a chat in OpenWebUI
2. Type a message like: "Search for OpenWebUI documentation"
3. The search should query your Meilisearch backend
4. Results should appear in the chat

---

## 🔍 Alternative: Using OpenWebUI's Built-in Search

OpenWebUI also supports direct document search in conversations:

### Enable Document Search

1. **Admin Panel** → **Settings** → **Documents**
2. Enable **RAG (Retrieval Augmented Generation)**
3. Upload documents to OpenWebUI
4. They'll be automatically indexed and searchable

### Configure RAG Settings

```bash
# Set via environment variables
RAG_EMBEDDING_MODEL=sentence-transformers/all-MiniLM-L6-v2
RAG_TOP_K=5
RAG_RELEVANCE_THRESHOLD=0.5
```

---

## 🎯 Custom Search Integration

For advanced users who want custom search:

### Create a Search Tool/Function

1. Go to **Admin Panel** → **Tools/Functions**
2. Create a new function:

```python
"""
title: Meilisearch Web Search
description: Search the web using Meilisearch backend
author: Your Name
version: 1.0.0
"""

import requests
from typing import Optional

class Tools:
    def __init__(self):
        self.base_url = "http://172.17.0.1:7700"
        self.master_key = "YOUR_MASTER_KEY_HERE"
        
    def search_web(self, query: str, limit: int = 5) -> str:
        """
        Search the web using Meilisearch
        :param query: Search query
        :param limit: Number of results
        :return: Search results
        """
        headers = {
            "Authorization": f"Bearer {self.master_key}",
            "Content-Type": "application/json"
        }
        
        payload = {
            "q": query,
            "limit": limit
        }
        
        response = requests.post(
            f"{self.base_url}/indexes/web_content/search",
            headers=headers,
            json=payload
        )
        
        if response.status_code == 200:
            results = response.json()
            hits = results.get("hits", [])
            
            if not hits:
                return "No results found."
            
            output = "Search Results:\n\n"
            for i, hit in enumerate(hits, 1):
                output += f"{i}. {hit.get('title', 'Untitled')}\n"
                output += f"   {hit.get('content', 'No content')[:200]}...\n"
                if 'url' in hit:
                    output += f"   URL: {hit['url']}\n"
                output += "\n"
            
            return output
        else:
            return f"Search failed: {response.status_code}"
```

---

## 📚 Additional Resources

- [OpenWebUI Documentation](https://docs.openwebui.com)
- [Meilisearch Search API](https://docs.meilisearch.com/reference/api/search.html)
- [RAG Configuration Guide](https://docs.openwebui.com/features/rag)

---

## 🐛 Troubleshooting

### Search Not Working?

1. **Check Meilisearch is running**:
   ```bash
   ./scripts/health-check.sh
   ```

2. **Verify network connectivity**:
   ```bash
   docker exec openwebui-ollama curl http://172.17.0.1:7700/health
   ```

3. **Check OpenWebUI logs**:
   ```bash
   docker logs openwebui-ollama --tail 50
   ```

4. **Verify master key**:
   ```bash
   curl -H "Authorization: Bearer YOUR_KEY" http://localhost:7700/version
   ```

### Common Issues

**Issue**: "Connection refused"
- **Solution**: Use correct host IP (`172.17.0.1` or `host.docker.internal`)

**Issue**: "Invalid API key"
- **Solution**: Check master key matches what's in `.env.secret`

**Issue**: "No results found"
- **Solution**: Make sure you've created an index and added documents

---

## 🎉 Success!

Once configured, you'll be able to:
- Search indexed content from within OpenWebUI chats
- Get relevant context for your AI conversations
- Enable RAG (Retrieval Augmented Generation) workflows

**Next Steps**: Index your own documents and content to make them searchable!
