# Setup Guide

## Prerequisites

### System Requirements
- Linux operating system (tested on Ubuntu/Debian)
- Python 3.8+ (if using Python components)
- Docker (optional, for containerized deployment)
- Root/sudo access for systemd service installation

### Required Software
- [ ] OpenWebUI (specify version)
- [ ] Search backend (e.g., Meilisearch, Elasticsearch, or custom)
- [ ] systemd (for service management)

## Installation Steps

### 1. Search Backend Setup

#### Option A: Meilisearch
```bash
# Install Meilisearch
curl -L https://install.meilisearch.com | sh

# Move binary to system path
sudo mv ./meilisearch /usr/local/bin/

# Create service user
sudo useradd -r -s /bin/false meilisearch

# Create data directory
sudo mkdir -p /var/lib/meilisearch
sudo chown meilisearch:meilisearch /var/lib/meilisearch
```

#### Option B: Elasticsearch
```bash
# Add Elasticsearch repository and install
# (Add specific commands based on distribution)
```

#### Option C: Custom Search Service
```bash
# Setup instructions for custom implementation
```

### 2. Configure Search Service

Create configuration file:
```bash
sudo mkdir -p /etc/openwebui-search
sudo nano /etc/openwebui-search/config.yml
```

Example configuration:
```yaml
search:
  backend: "meilisearch"
  host: "localhost"
  port: 7700
  master_key: "YOUR_MASTER_KEY"
  
discovery:
  method: "dns"  # or "static", "consul", "mdns"
  refresh_interval: 30
  
durability:
  auto_restart: true
  health_check_interval: 10
  max_retries: 5
  retry_backoff: 2
```

### 3. OpenWebUI Configuration

Update OpenWebUI configuration to enable search:
```bash
# Location of OpenWebUI config (update as needed)
nano ~/.config/openwebui/config.json
```

Add search configuration:
```json
{
  "search": {
    "enabled": true,
    "endpoint": "http://localhost:7700",
    "auto_discover": true
  }
}
```

### 4. Create Systemd Services

#### Search Backend Service
```bash
sudo cp services/search-backend.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable search-backend.service
sudo systemctl start search-backend.service
```

#### Discovery Service (if using separate service)
```bash
sudo cp services/search-discovery.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable search-discovery.service
sudo systemctl start search-discovery.service
```

### 5. Verify Installation

```bash
# Check service status
sudo systemctl status search-backend.service

# Test search endpoint
curl http://localhost:7700/health

# Check OpenWebUI logs
journalctl -u openwebui -f
```

## Post-Installation

### Initial Index Creation
```bash
# Run indexing script (to be created)
./scripts/create-initial-index.sh
```

### Test Search Functionality
1. Open OpenWebUI in browser
2. Navigate to search interface
3. Perform test query
4. Verify results are returned

### Monitor Services
```bash
# Watch service logs
journalctl -u search-backend.service -f

# Check service discovery
./scripts/check-discovery.sh
```

## Troubleshooting

### Service won't start
- Check logs: `journalctl -u search-backend.service -n 50`
- Verify configuration file syntax
- Check port availability: `sudo netstat -tlnp | grep 7700`

### Connection issues
- Verify firewall settings
- Check network connectivity
- Review discovery service logs

### Search not working
- Verify index exists
- Check search backend health
- Review OpenWebUI configuration

## Next Steps

- [ ] Set up monitoring
- [ ] Configure backups
- [ ] Implement log rotation
- [ ] Set up alerting
- [ ] Document custom configurations
