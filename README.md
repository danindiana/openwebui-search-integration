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

## 📑 Table of Contents

- [Features](#-features)
- [What's New](#-whats-new-in-v11)
- [Quick Start](#-quick-start)
- [Workflow Diagrams](#-workflow-diagrams)
  - [Deployment Workflow](#deployment-workflow)
  - [Search Data Flow](#search-data-flow)
  - [Document Processing Flow](#document-processing-flow)
  - [Service Discovery & Health Monitoring](#service-discovery--health-monitoring)
  - [Script Execution Flow](#script-execution-flow)
  - [API Interaction Patterns](#api-interaction-patterns)
- [Architecture Overview](#️-architecture-overview)
  - [System Architecture](#system-architecture)
  - [Component Architecture](#component-architecture)
- [Development & Git Workflow](#-development--git-workflow)
  - [Git Branch Strategy](#git-branch-strategy)
  - [Contribution Workflow](#contribution-workflow)
  - [Container Lifecycle](#container-lifecycle)
  - [Data Persistence Model](#data-persistence-model)
- [Documentation](#-documentation)
- [Contributing](#-contributing)
- [License](#-license)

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

## 📊 Workflow Diagrams

### Deployment Workflow

```mermaid
sequenceDiagram
    participant User
    participant Script as start-docker.sh
    participant Docker as Docker Engine
    participant Meilisearch
    participant Tika
    participant Health as health-check.sh

    User->>Script: Execute deployment
    Script->>Docker: docker-compose up -d
    Docker->>Meilisearch: Start container (port 7700)
    Docker->>Tika: Start container (port 9998)

    Note over Meilisearch: Wait for startup (10s)
    Meilisearch->>Meilisearch: Initialize search index

    Note over Tika: Wait for startup (30s)
    Tika->>Tika: Load document parsers

    Script->>Health: Run health checks
    Health->>Meilisearch: GET /health
    Meilisearch-->>Health: 200 OK
    Health->>Tika: GET /tika
    Tika-->>Health: 200 OK
    Health-->>User: ✅ All services healthy
```

### Search Data Flow

```mermaid
sequenceDiagram
    participant User
    participant OpenWebUI
    participant Meilisearch
    participant Index as Search Index

    User->>OpenWebUI: Enter search query
    OpenWebUI->>Meilisearch: POST /indexes/{index}/search
    Note over Meilisearch: Parse query<br/>Apply filters<br/>Rank results
    Meilisearch->>Index: Query index
    Index-->>Meilisearch: Matching documents
    Meilisearch->>Meilisearch: Score & rank results
    Meilisearch-->>OpenWebUI: JSON response<br/>(< 50ms typical)
    OpenWebUI-->>User: Display results
```

### Document Processing Flow

```mermaid
flowchart TD
    Start([📄 Document Upload]) --> CheckType{Document Type?}

    CheckType -->|PDF, DOCX, etc.| Tika[Apache Tika<br/>Text Extraction]
    CheckType -->|Plain Text| DirectIndex[Direct Indexing]

    Tika --> Extract[Extract Text Content<br/>Parse Metadata]
    Extract --> Clean[Clean & Normalize Text]

    Clean --> Index[Index in Meilisearch]
    DirectIndex --> Index

    Index --> Store[(Store in Search Index)]
    Store --> Ready([✅ Searchable])

    style Start fill:#e3f2fd
    style Tika fill:#f3e5f5
    style Index fill:#fff3e0
    style Store fill:#c8e6c9
    style Ready fill:#c8e6c9
```

### Service Discovery & Health Monitoring

```mermaid
graph TB
    subgraph "Discovery Methods"
        Static[Static Configuration<br/>.env, config.yml]
        DNS[DNS Service Records<br/>_meilisearch._tcp]
        mDNS[mDNS/Zeroconf<br/>Local Discovery]
        Registry[Service Registry<br/>Consul/etcd]
    end

    subgraph "Health Check System"
        Script[health-check.sh]
        HTTP[HTTP Health Endpoints]
        Docker[Docker Healthcheck]
    end

    subgraph "Services"
        M[Meilisearch :7700]
        T[Tika :9998]
    end

    Static -.->|Primary| M
    Static -.->|Primary| T
    DNS -.->|Fallback| M
    mDNS -.->|Local| M
    Registry -.->|Enterprise| M

    Script -->|curl /health| M
    Script -->|curl /tika| T
    Docker -->|Container Health| M
    Docker -->|Container Health| T
    HTTP -->|Monitor| M
    HTTP -->|Monitor| T

    style M fill:#fff3e0
    style T fill:#f3e5f5
    style Script fill:#bbdefb
```

### Script Execution Flow

```mermaid
flowchart TD
    Start([User Action]) --> Choice{Which Script?}

    Choice -->|Deploy| StartDocker[start-docker.sh]
    Choice -->|Test| TestStack[test-stack.sh]
    Choice -->|Process Doc| ProcessDoc[process-document.sh]
    Choice -->|Health Check| HealthCheck[health-check.sh]
    Choice -->|Stop| StopDocker[stop-docker.sh]

    StartDocker --> CheckEnv{.env exists?}
    CheckEnv -->|No| Error1[❌ Error: Create .env]
    CheckEnv -->|Yes| DockerUp[docker-compose up -d]
    DockerUp --> Wait[Wait for startup]
    Wait --> HealthCheck

    TestStack --> TestMeili[Test Meilisearch API]
    TestStack --> TestTika[Test Tika API]
    TestMeili --> Results
    TestTika --> Results

    ProcessDoc --> CheckFile{File exists?}
    CheckFile -->|No| Error2[❌ Error: File not found]
    CheckFile -->|Yes| SendTika[Send to Tika]
    SendTika --> GetText[Extract text]
    GetText --> IndexMeili[Index in Meilisearch]
    IndexMeili --> Success1[✅ Document indexed]

    HealthCheck --> CheckMeili{Meilisearch OK?}
    HealthCheck --> CheckTika{Tika OK?}
    CheckMeili -->|Yes| Status1[✅ Healthy]
    CheckMeili -->|No| Status2[❌ Unhealthy]
    CheckTika -->|Yes| Status3[✅ Healthy]
    CheckTika -->|No| Status4[❌ Unhealthy]

    StopDocker --> DockerDown[docker-compose down]
    DockerDown --> Stopped[✅ Services stopped]

    Results --> Display[Display test results]

    style StartDocker fill:#e3f2fd
    style TestStack fill:#e3f2fd
    style ProcessDoc fill:#e3f2fd
    style HealthCheck fill:#e3f2fd
    style StopDocker fill:#e3f2fd
    style Success1 fill:#c8e6c9
    style Stopped fill:#c8e6c9
```

### API Interaction Patterns

```mermaid
sequenceDiagram
    autonumber
    participant Client as Client Application
    participant Meili as Meilisearch API
    participant Index as Search Index
    participant Tika as Apache Tika

    Note over Client,Tika: Document Indexing Flow

    Client->>Tika: PUT /tika (document binary)
    Tika->>Tika: Parse & extract text
    Tika-->>Client: Extracted text (JSON)

    Client->>Meili: POST /indexes/documents/add
    Note over Meili: Validate & process
    Meili->>Index: Store document
    Index-->>Meili: Confirmation
    Meili-->>Client: Task UID

    Note over Client,Tika: Search Query Flow

    Client->>Meili: POST /indexes/{index}/search<br/>{q: "query", limit: 20}
    Meili->>Index: Execute search
    Index->>Index: Rank by relevance
    Index-->>Meili: Matching docs
    Meili-->>Client: Results (< 50ms)

    Note over Client,Tika: Health Check Flow

    Client->>Meili: GET /health
    Meili-->>Client: {status: "available"}
    Client->>Tika: GET /tika
    Tika-->>Client: {version: "2.x.x"}
```

---

## 🏗️ Architecture Overview

### Project Objectives

This project provides a production-ready search backend for OpenWebUI with three core objectives:

1. **High-Performance Search**: Enable fast, relevant search capabilities using Meilisearch
2. **Durable Connection**: Ensure services remain connected and resilient to system restarts with Docker health checks and restart policies
3. **Auto-Discovery**: Implement automatic service discovery so OpenWebUI can find and connect to search services without manual configuration

### System Architecture

```mermaid
graph TB
    subgraph "User Layer"
        User[👤 User]
    end

    subgraph "Frontend Layer"
        OpenWebUI[🌐 OpenWebUI<br/>Web Interface]
    end

    subgraph "Integration Layer"
        Scripts[📜 Scripts<br/>Management & Testing]
        Discovery[🔍 Service Discovery<br/>Auto-configuration]
    end

    subgraph "Backend Services"
        Meilisearch[⚡ Meilisearch<br/>Search Engine<br/>Port: 7700]
        Tika[📄 Apache Tika<br/>Document Processor<br/>Port: 9998]
    end

    subgraph "Storage Layer"
        SearchData[(🗄️ Search Index<br/>./data/meilisearch)]
        DocCache[(📦 Document Cache)]
    end

    User -->|Search Queries| OpenWebUI
    OpenWebUI -->|REST API| Meilisearch
    OpenWebUI -->|Document Upload| Tika
    Scripts -->|Management| Meilisearch
    Scripts -->|Health Checks| Tika
    Discovery -->|Auto-configure| OpenWebUI
    Tika -->|Extract Text| Meilisearch
    Meilisearch -->|Persist| SearchData
    Tika -->|Cache| DocCache

    style User fill:#e1f5ff
    style OpenWebUI fill:#bbdefb
    style Meilisearch fill:#fff3e0
    style Tika fill:#f3e5f5
    style SearchData fill:#c8e6c9
    style DocCache fill:#c8e6c9
```

### Component Architecture

```mermaid
graph LR
    subgraph "Configuration"
        ENV[.env<br/>Environment]
        CONFIG[config.yml<br/>Settings]
        COMPOSE[docker-compose.yml<br/>Services]
    end

    subgraph "Application"
        MEILI[Meilisearch Container]
        TIKA[Tika Container]
    end

    subgraph "Management"
        HEALTH[health-check.sh]
        START[start-docker.sh]
        STOP[stop-docker.sh]
        TEST[test-stack.sh]
        PROCESS[process-document.sh]
    end

    ENV --> COMPOSE
    CONFIG --> COMPOSE
    COMPOSE --> MEILI
    COMPOSE --> TIKA
    START --> COMPOSE
    STOP --> COMPOSE
    HEALTH --> MEILI
    HEALTH --> TIKA
    TEST --> MEILI
    PROCESS --> TIKA
    TIKA --> MEILI

    style ENV fill:#ffebee
    style CONFIG fill:#ffebee
    style COMPOSE fill:#e3f2fd
    style MEILI fill:#fff3e0
    style TIKA fill:#f3e5f5
```

### Directory Structure

```
openwebui-search-integration/
├── README.md                          # Project documentation
├── QUICKSTART.md                      # Quick start guide
├── CONTRIBUTING.md                    # Contribution guidelines
├── LICENSE                            # MIT License
├── .env.example                       # Environment template
├── docker-compose.yml                 # Docker services configuration
├── config/                            # Configuration files
│   ├── config.yml                     # Main configuration
│   └── config.example.yml             # Configuration template
├── docs/                              # Detailed documentation
│   ├── ARCHITECTURE.md                # System architecture
│   ├── SETUP_GUIDE.md                 # Installation guide
│   ├── OPENWEBUI_INTEGRATION.md       # OpenWebUI integration
│   └── TIKA_INTEGRATION.md            # Apache Tika setup
├── scripts/                           # Management scripts
│   ├── start-docker.sh                # Start services
│   ├── stop-docker.sh                 # Stop services
│   ├── health-check.sh                # Health monitoring
│   ├── test-stack.sh                  # Integration tests
│   ├── process-document.sh            # Document processing
│   └── setup-openwebui-integration.sh # OpenWebUI setup
├── services/                          # Systemd service files
└── data/                              # Persistent data (created at runtime)
    └── meilisearch/                   # Search index storage
```

---

## 🔄 Development & Git Workflow

### Git Branch Strategy

```mermaid
gitGraph
    commit id: "Initial commit"
    commit id: "Add basic structure"
    branch develop
    checkout develop
    commit id: "Add Meilisearch"
    commit id: "Add Docker compose"
    branch feature/tika-integration
    checkout feature/tika-integration
    commit id: "Add Tika service"
    commit id: "Add document processing"
    checkout develop
    merge feature/tika-integration
    commit id: "Test integration"
    checkout main
    merge develop tag: "v1.1.0"
    checkout develop
    branch feature/new-feature
    checkout feature/new-feature
    commit id: "Work in progress"
```

### Contribution Workflow

```mermaid
flowchart LR
    Start([Start Contributing]) --> Fork[Fork Repository]
    Fork --> Clone[Clone Locally]
    Clone --> Branch[Create Feature Branch]
    Branch --> Code[Write Code]
    Code --> Test{Tests Pass?}
    Test -->|No| Fix[Fix Issues]
    Fix --> Code
    Test -->|Yes| Commit[Commit Changes]
    Commit --> Push[Push to Fork]
    Push --> PR[Create Pull Request]
    PR --> Review{Code Review}
    Review -->|Changes Requested| Code
    Review -->|Approved| Merge[Merge to Main]
    Merge --> End([Done!])

    style Start fill:#e3f2fd
    style Test fill:#fff3e0
    style Review fill:#fff3e0
    style Merge fill:#c8e6c9
    style End fill:#c8e6c9
```

### Container Lifecycle

```mermaid
stateDiagram-v2
    [*] --> Configured: docker-compose.yml
    Configured --> Starting: docker-compose up
    Starting --> HealthCheck: Container running

    state HealthCheck {
        [*] --> Checking
        Checking --> Healthy: Passes
        Checking --> Unhealthy: Fails
        Unhealthy --> Checking: Retry
    }

    HealthCheck --> Running: All healthy
    Running --> Running: Serving requests
    Running --> Stopping: docker-compose down
    Running --> Restarting: Crash detected
    Restarting --> HealthCheck: restart policy
    Stopping --> [*]

    note right of Running
        Meilisearch: Port 7700
        Tika: Port 9998
    end note
```

### Data Persistence Model

```mermaid
graph LR
    subgraph "Container Runtime"
        MC[Meilisearch Container]
        TC[Tika Container]
    end

    subgraph "Docker Volumes"
        V1[./data/meilisearch]
    end

    subgraph "Persistent Data"
        IDX[Search Indexes]
        META[Metadata]
        CFG[Configuration]
    end

    MC -->|Mount| V1
    V1 -->|Store| IDX
    V1 -->|Store| META
    V1 -->|Store| CFG

    TC -.->|Ephemeral| TC

    note1[Container restart preserves data]
    note2[Tika is stateless]

    style MC fill:#fff3e0
    style TC fill:#f3e5f5
    style V1 fill:#c8e6c9
    style IDX fill:#e8f5e9
    style META fill:#e8f5e9
    style CFG fill:#e8f5e9
```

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
