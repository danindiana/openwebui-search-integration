# Quick Start Guide

## ✅ Search Backend is Running!

Your Meilisearch instance is now running via Docker.

### Service Information
- **URL:** http://localhost:7700
- **Master Key:** `your_secure_master_key_change_this`
- **Dashboard:** http://localhost:7700 (open in browser)
- **Container:** openwebui-meilisearch

### Common Commands

```bash
# Check service health
cd scripts
./health-check.sh

# View logs
docker-compose logs -f

# View last 50 log lines
docker-compose logs --tail=50

# Stop service
./scripts/stop-docker.sh

# Start service
./scripts/start-docker.sh

# Restart service
docker-compose restart

# Check container status
docker ps | grep meilisearch
```

### Testing the Search API

```bash
# Basic health check
curl http://localhost:7700/health

# Get version info (requires master key)
curl -H "Authorization: Bearer your_secure_master_key_change_this" \
  http://localhost:7700/version

# Create a test index
curl -X POST 'http://localhost:7700/indexes' \
  -H 'Content-Type: application/json' \
  -H 'Authorization: Bearer your_secure_master_key_change_this' \
  --data-binary '{
    "uid": "test_index",
    "primaryKey": "id"
  }'

# Add test documents
curl -X POST 'http://localhost:7700/indexes/test_index/documents' \
  -H 'Content-Type: application/json' \
  -H 'Authorization: Bearer your_secure_master_key_change_this' \
  --data-binary '[
    {
      "id": 1,
      "title": "Test Document",
      "content": "This is a test document for OpenWebUI search"
    }
  ]'

# Search test
curl -X POST 'http://localhost:7700/indexes/test_index/search' \
  -H 'Content-Type: application/json' \
  -H 'Authorization: Bearer your_secure_master_key_change_this' \
  --data-binary '{
    "q": "test"
  }'
```

### Next Steps

1. **Secure the Master Key**
   - Edit `docker-compose.yml`
   - Change `MEILI_MASTER_KEY` to a secure random string
   - Restart: `docker-compose restart`

2. **Configure OpenWebUI**
   - Add search endpoint to OpenWebUI configuration
   - Set master key in OpenWebUI settings
   - Enable search functionality

3. **Create Indexes**
   - Design your search schema
   - Create indexes for your data
   - Start indexing content

4. **Make it Production-Ready**
   - Change `MEILI_ENV` to `production` in docker-compose.yml
   - Set up SSL/TLS (reverse proxy)
   - Configure firewall rules
   - Set up monitoring and backups

5. **Auto-Discovery Setup**
   - Configure DNS records (if using DNS discovery)
   - Set up service registry (if using Consul)
   - Or use the static configuration in `config/config.yml`

### Troubleshooting

**Container won't start:**
```bash
docker-compose logs
docker ps -a | grep meilisearch
```

**Port 7700 already in use:**
```bash
sudo netstat -tlnp | grep 7700
# Stop the conflicting service or change port in docker-compose.yml
```

**Permission issues with data directory:**
```bash
sudo chown -R $USER:$USER data/
```

### Resources

- Meilisearch Documentation: https://docs.meilisearch.com
- API Reference: https://docs.meilisearch.com/reference/api/
- Search Parameters: https://docs.meilisearch.com/reference/api/search.html
