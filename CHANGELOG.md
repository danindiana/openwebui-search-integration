# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.1.0] - 2025-10-20

### Added
- **Apache Tika Integration** for document processing
  - Support for 1000+ file formats (PDF, DOC, DOCX, XLS, XLSX, PPT, PPTX, etc.)
  - Automatic text extraction from documents
  - Automated indexing pipeline to Meilisearch
  - New service: `tika` running on port 9998
  - New script: `scripts/process-document.sh` for document processing
  - Comprehensive documentation in `docs/TIKA_INTEGRATION.md`
  - Quick reference guide: `TIKA_ENABLED.md`
  
- **OpenWebUI Integration Guide**
  - Step-by-step configuration instructions
  - Multiple integration methods (env vars, admin panel, docker-compose)
  - Custom search function examples
  - Troubleshooting section
  - File: `docs/OPENWEBUI_INTEGRATION.md`
  
- **Search Setup Documentation**
  - Quick reference for enabling search in OpenWebUI
  - Configuration parameters and examples
  - Testing instructions
  - File: `SEARCH_ENABLED.md`

- **Helper Scripts**
  - `scripts/enable-openwebui-search.sh` - Quick OpenWebUI search setup
  - `scripts/process-document.sh` - Document processing and indexing

### Changed
- Updated `docker-compose.yml` to include Tika service
- Enhanced `README.md` with Tika integration information
- Improved documentation structure with integration guides

### Technical Details
- Tika version: 3.2.3 (Apache)
- Memory limits: 2GB for Tika container
- Health checks: Added for Tika service
- Network: Shared network with Meilisearch

---

## [1.0.0] - 2025-10-20

### Added
- Initial release of OpenWebUI Search Integration
- **Meilisearch Backend** (v1.5.1)
  - Production-ready configuration
  - Secure master key authentication
  - Docker-based deployment
  - Auto-restart policy
  - Health checks
  - Persistent data storage
  
- **Documentation**
  - Comprehensive README
  - Quick Start Guide (QUICKSTART.md)
  - Setup Guide (docs/SETUP_GUIDE.md)
  - Architecture documentation (docs/ARCHITECTURE.md)
  - Contributing guidelines (CONTRIBUTING.md)
  - Test results (TEST_RESULTS.md)
  
- **Scripts**
  - `scripts/start-docker.sh` - Start services
  - `scripts/stop-docker.sh` - Stop services
  - `scripts/health-check.sh` - Service health verification
  - `scripts/test-stack.sh` - Comprehensive test suite
  
- **Security**
  - Environment-based configuration
  - .env.secret for sensitive data (gitignored)
  - .env.example template for users
  - No hardcoded secrets
  - Production mode enabled
  
- **Testing**
  - 12 comprehensive tests
  - 92% pass rate
  - Performance benchmarks
  - Search functionality tests
  - Durability tests
  
- **Project Setup**
  - MIT License
  - Git repository initialized
  - GitHub repository created
  - Pre-push security checklist
  - .gitignore configured

### Fixed
- Removed large Meilisearch binary from repository (git history cleaned)
- Fixed health check to use IPv4 explicitly
- Corrected environment variable handling in docker-compose

### Security
- Changed default master key to secure random value
- Implemented environment variable-based secrets
- Added security audit process
- Configured proper .gitignore rules

---

## Project Links

- **Repository**: https://github.com/danindiana/openwebui-search-integration
- **Issues**: https://github.com/danindiana/openwebui-search-integration/issues
- **Discussions**: https://github.com/danindiana/openwebui-search-integration/discussions

---

## Release Notes Format

Each release includes:
- **Added**: New features
- **Changed**: Changes in existing functionality
- **Deprecated**: Soon-to-be removed features
- **Removed**: Removed features
- **Fixed**: Bug fixes
- **Security**: Security improvements

---

*For upgrade instructions, see [UPGRADE.md](UPGRADE.md)*  
*For contribution guidelines, see [CONTRIBUTING.md](CONTRIBUTING.md)*
