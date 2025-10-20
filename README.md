# OpenWebUI Search Integration

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Docker](https://img.shields.io/badge/docker-ready-blue.svg)](https://www.docker.com/)
[![Meilisearch](https://img.shields.io/badge/meilisearch-v1.5-orange.svg)](https://www.meilisearch.com/)

**A production-ready search backend integration for OpenWebUI with durable connections and auto-discovery support.**

---

## ✨ Features

- 🚀 **Quick Setup**: Deploy Meilisearch search backend in minutes
- 🔒 **Secure**: Production-ready with configurable authentication
- 💪 **Durable**: Auto-restart, health checks, and persistent storage
- 🔍 **Auto-Discovery**: Multiple discovery methods (static, DNS, mDNS, service registry)
- ⚡ **High Performance**: Sub-millisecond search response times
- � **Document Processing**: Apache Tika integration for 1000+ file formats
- �📚 **Well Documented**: Comprehensive guides and examples
- 🧪 **Tested**: Full test suite included

---

## 🆕 What's New in v1.1

✨ **Apache Tika Integration** - Process and index documents in 1000+ formats:
- Extract text from PDF, Word, Excel, PowerPoint
- Process emails (EML, MSG) and archives (ZIP, TAR)
- Automatic text extraction and Meilisearch indexing
- Simple command-line tool: `./scripts/process-document.sh`

See [TIKA_ENABLED.md](TIKA_ENABLED.md) for details.

---

---

## 📋 Quick Start

```bash
# Clone the repository
git clone <your-repo-url>
cd openwebui-search-integration

# Copy environment template
cp .env.example .env

# Generate a secure master key
openssl rand -hex 32

# Edit .env and add your generated key
nano .env

# Start the service
./scripts/start-docker.sh

# Verify it's working
./scripts/health-check.sh
./scripts/test-stack.sh
```

**That's it!** Your search backend is now running on `http://localhost:7700`

---

## Project Overview

This project aims to activate and configure search functionality for OpenWebUI on this system, with a focus on making the connection durable and auto-discoverable.

## Objectives

1. **Activate Search Functionality**: Enable search capabilities within OpenWebUI
2. **Durable Connection**: Ensure the search service remains connected and resilient to system restarts
3. **Auto-Discovery**: Implement automatic service discovery so OpenWebUI can find and connect to search services without manual configuration

## Architecture Components

### 1. Search Service
- [ ] Identify search backend (e.g., Elasticsearch, Meilisearch, or custom)
- [ ] Configure search service for local/remote deployment
- [ ] Set up search indexing

### 2. OpenWebUI Integration
- [ ] Configure OpenWebUI search settings
- [ ] Establish connection parameters
- [ ] Test search functionality

### 3. Service Discovery
- [ ] Implement service discovery mechanism (DNS, Consul, Zeroconf, etc.)
- [ ] Configure auto-discovery for search backend
- [ ] Handle dynamic IP/port changes

### 4. Durability & Persistence
- [ ] Create systemd service files (or equivalent)
- [ ] Configure automatic restart policies
- [ ] Set up health checks and monitoring
- [ ] Implement connection retry logic

## Directory Structure

```
openwebui-search-integration_20251020_051251/
├── README.md                 # This file
├── docs/                     # Additional documentation
├── config/                   # Configuration files
├── scripts/                  # Setup and maintenance scripts
├── services/                 # Systemd service files
└── tests/                    # Testing scripts
```

## Getting Started

### Prerequisites
- OpenWebUI installed and running
- Search backend (specify which one)
- System access for service configuration

### Installation Steps
1. Configure search backend
2. Set up service discovery
3. Configure OpenWebUI connection
4. Enable and start systemd services
5. Verify auto-discovery and durability

## Configuration

(To be documented as the project progresses)

## Testing

(Testing procedures to be added)

## Troubleshooting

(Common issues and solutions to be documented)

## References

- OpenWebUI Documentation: [Add link]
- Search Backend Documentation: [Add link]
- Service Discovery Resources: [Add link]

---

## 📖 Documentation

### Getting Started
- **[Quick Start Guide](QUICKSTART.md)** - Get started in 5 minutes
- **[Setup Guide](docs/SETUP_GUIDE.md)** - Detailed installation instructions
- **[Search Enabled](SEARCH_ENABLED.md)** - OpenWebUI search configuration

### Integrations
- **[OpenWebUI Integration](docs/OPENWEBUI_INTEGRATION.md)** - Connect OpenWebUI to search
- **[Tika Integration](docs/TIKA_INTEGRATION.md)** - Document processing guide
- **[Tika Quick Reference](TIKA_ENABLED.md)** - Quick start for document processing

### Reference
- **[Architecture](docs/ARCHITECTURE.md)** - System design and components
- **[Contributing](CONTRIBUTING.md)** - How to contribute to this project
- **[Test Results](TEST_RESULTS.md)** - Latest test suite results

---

## 🤝 Contributing

Contributions are welcome! Please read [CONTRIBUTING.md](CONTRIBUTING.md) for details on our code of conduct and the process for submitting pull requests.

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 🙏 Acknowledgments

- [Meilisearch](https://www.meilisearch.com/) - Fast and relevant search engine
- [OpenWebUI](https://github.com/open-webui/open-webui) - Open-source AI interface
- All contributors who help improve this project

---

## 📞 Support

- 🐛 **Issues**: [GitHub Issues](../../issues)
- 💬 **Discussions**: [GitHub Discussions](../../discussions)
- 📚 **Documentation**: Check the `docs/` directory

---

**Made with ❤️ for the OpenWebUI community**
