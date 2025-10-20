# Apache Tika Integration Guide

## Overview

Apache Tika is a content analysis toolkit that detects and extracts metadata and text from over a thousand different file types. This integration enables OpenWebUI to process and index documents in various formats for powerful search capabilities.

## 🎯 What This Enables

- **Extract text** from PDFs, Word docs, Excel, PowerPoint, and more
- **Index documents** automatically in Meilisearch
- **Search document content** from OpenWebUI chats
- **Support 1000+ file formats** including:
  - PDF, DOC, DOCX, XLS, XLSX, PPT, PPTX
  - ODT, ODS, ODP (OpenOffice)
  - HTML, XML, TXT, RTF, CSV
  - Images with text (OCR capabilities)
  - Email formats (EML, MSG)
  - Archive formats (ZIP, TAR, etc.)

---

## 🚀 Quick Start

### Step 1: Start Tika Service

```bash
cd /home/smduck/programs/openwebui-search-integration_20251020_051251

# Start Tika (will pull image on first run)
docker-compose up -d tika

# Check status
docker-compose ps
```

### Step 2: Verify Tika is Running

```bash
# Check health
curl http://localhost:9998/tika

# Should return: "This is Tika Server..."
```

### Step 3: Process Documents

```bash
# Process a single document
./scripts/process-document.sh /path/to/document.pdf

# Process entire directory
./scripts/process-document.sh /path/to/documents/

# Process current directory
./scripts/process-document.sh .
```

---

## 📊 Architecture

```
┌─────────────┐
│  Document   │
│  (PDF/DOC)  │
└──────┬──────┘
       │
       ▼
┌─────────────────────┐
│   Apache Tika       │  ← Extracts text & metadata
│   (Port 9998)       │
└──────┬──────────────┘
       │
       ▼ (extracted text)
┌─────────────────────┐
│   Meilisearch       │  ← Indexes content
│   (Port 7700)       │
└──────┬──────────────┘
       │
       ▼ (search queries)
┌─────────────────────┐
│    OpenWebUI        │  ← User searches
│   (Port 3000)       │
└─────────────────────┘
```

---

## 🛠️ Usage Examples

### Example 1: Extract Text from PDF

```bash
# Direct Tika API call
curl -T document.pdf http://localhost:9998/tika -H "Accept: text/plain"
```

### Example 2: Get Document Metadata

```bash
# Extract metadata as JSON
curl -T document.pdf http://localhost:9998/meta -H "Accept: application/json"
```

### Example 3: Process and Index

```bash
# Use the automated script
./scripts/process-document.sh myfile.docx

# Output:
# ✓ Tika server is running
# ✓ Meilisearch is running
# ✓ Extracted 1234 words
# ✓ Document indexed successfully
```

### Example 4: Batch Process Directory

```bash
# Process all documents in ~/Documents
./scripts/process-document.sh ~/Documents

# Processes: PDF, DOC, DOCX, XLS, XLSX, PPT, PPTX, ODT, TXT, HTML
```

---

## 🔧 Configuration

### Docker Compose Settings

The Tika service is configured in `docker-compose.yml`:

```yaml
tika:
  image: apache/tika:latest
  container_name: openwebui-tika
  ports:
    - "9998:9998"
  restart: unless-stopped
  healthcheck:
    test: ["CMD", "curl", "-f", "http://127.0.0.1:9998/tika"]
    interval: 10s
    timeout: 5s
    retries: 5
    start_period: 30s
  networks:
    - openwebui-network
  mem_limit: 2g          # Limit memory usage
  mem_reservation: 512m  # Reserve minimum memory
```

### Memory Settings

Tika can be memory-intensive with large documents. Adjust in `docker-compose.yml`:

```yaml
# For large documents (PDFs > 100MB)
mem_limit: 4g
mem_reservation: 1g

# For light usage (small docs only)
mem_limit: 1g
mem_reservation: 256m
```

### Environment Variables

You can customize Tika behavior with environment variables:

```yaml
tika:
  environment:
    - TIKA_SERVER_HOST=0.0.0.0
    - TIKA_SERVER_PORT=9998
    - TIKA_OCR_LANGUAGE=eng+fra+spa  # Enable multiple OCR languages
```

---

## 🔌 API Reference

### Tika Endpoints

| Endpoint | Method | Description | Accept Header |
|----------|--------|-------------|---------------|
| `/tika` | PUT | Extract text | `text/plain` |
| `/meta` | PUT | Extract metadata | `application/json` |
| `/detect/stream` | PUT | Detect MIME type | `text/plain` |
| `/tika/form` | POST | Upload via form | `text/plain` |
| `/rmeta` | PUT | Recursive metadata | `application/json` |

### Example API Calls

#### 1. Extract Plain Text

```bash
curl -T document.pdf \
  http://localhost:9998/tika \
  -H "Accept: text/plain"
```

#### 2. Extract HTML

```bash
curl -T document.pdf \
  http://localhost:9998/tika \
  -H "Accept: text/html"
```

#### 3. Detect File Type

```bash
curl -T unknown_file \
  http://localhost:9998/detect/stream
```

#### 4. Get Detailed Metadata

```bash
curl -T document.pdf \
  http://localhost:9998/rmeta/text \
  -H "Accept: application/json" | jq
```

---

## 🔍 Integration with OpenWebUI

### Option 1: Automated Processing (Recommended)

Use the provided script to process documents:

```bash
# Process documents
./scripts/process-document.sh /path/to/docs/

# Documents are automatically:
# 1. Text extracted via Tika
# 2. Indexed in Meilisearch
# 3. Searchable in OpenWebUI
```

### Option 2: Custom Python Integration

```python
import requests
import json

TIKA_URL = "http://localhost:9998"
MEILI_URL = "http://localhost:7700"
MEILI_KEY = "your_master_key"

def process_document(file_path):
    # Extract text from document
    with open(file_path, 'rb') as f:
        text = requests.put(
            f"{TIKA_URL}/tika",
            data=f,
            headers={"Accept": "text/plain"}
        ).text
    
    # Get metadata
    with open(file_path, 'rb') as f:
        metadata = requests.put(
            f"{TIKA_URL}/meta",
            data=f,
            headers={"Accept": "application/json"}
        ).json()
    
    # Index in Meilisearch
    doc = {
        "id": hash(file_path),
        "title": metadata.get("dc:title", file_path),
        "content": text,
        "content_type": metadata.get("Content-Type"),
        "file_path": file_path
    }
    
    response = requests.post(
        f"{MEILI_URL}/indexes/openwebui_data/documents",
        headers={
            "Content-Type": "application/json",
            "Authorization": f"Bearer {MEILI_KEY}"
        },
        json=[doc]
    )
    
    return response.json()

# Process a document
result = process_document("/path/to/document.pdf")
print(f"Indexed with task ID: {result['taskUid']}")
```

### Option 3: Watch Folder Automation

Create a folder watcher that automatically processes new documents:

```bash
#!/bin/bash
# watch-documents.sh

WATCH_DIR="/path/to/watch"
SCRIPT_DIR="$(dirname "$0")"

inotifywait -m -e close_write --format '%w%f' "$WATCH_DIR" | while read FILE
do
    echo "New document detected: $FILE"
    "$SCRIPT_DIR/process-document.sh" "$FILE"
done
```

---

## 🎨 Supported Formats

### Documents
- **PDF**: .pdf
- **Microsoft Office**: .doc, .docx, .xls, .xlsx, .ppt, .pptx
- **OpenOffice**: .odt, .ods, .odp
- **Rich Text**: .rtf

### Text & Web
- **Plain Text**: .txt, .csv, .tsv
- **Markup**: .html, .htm, .xml, .json
- **Markdown**: .md, .markdown

### Images (with OCR)
- **Images**: .jpg, .jpeg, .png, .tiff, .bmp, .gif
- *Note*: Requires Tesseract OCR in Tika container

### Email
- **Email**: .eml, .msg, .mbox

### Archives
- **Compressed**: .zip, .tar, .gz, .7z, .rar
- *Note*: Extracts and processes contained files

### Code & Data
- **Source Code**: .java, .py, .js, .c, .cpp, .h
- **Data**: .json, .xml, .yaml, .sql

---

## 📈 Performance Tips

### 1. Batch Processing

Process multiple documents efficiently:

```bash
# Process all PDFs in parallel (4 at a time)
find /path/to/docs -name "*.pdf" -print0 | \
  xargs -0 -P 4 -I {} ./scripts/process-document.sh {}
```

### 2. Memory Optimization

For large documents, increase Tika memory:

```yaml
tika:
  mem_limit: 4g
  environment:
    - JAVA_OPTS=-Xmx3g -Xms1g
```

### 3. Filter by Size

Skip very large files that might cause issues:

```bash
# Only process files under 50MB
find /path/to/docs -type f -size -50M -name "*.pdf" \
  -exec ./scripts/process-document.sh {} \;
```

### 4. Progress Monitoring

Track processing progress:

```bash
# Count total documents
TOTAL=$(find /path/to/docs -name "*.pdf" | wc -l)
echo "Processing $TOTAL documents..."

# Process with counter
COUNT=0
find /path/to/docs -name "*.pdf" | while read FILE; do
    ((COUNT++))
    echo "[$COUNT/$TOTAL] Processing: $FILE"
    ./scripts/process-document.sh "$FILE"
done
```

---

## 🐛 Troubleshooting

### Tika Server Not Responding

**Problem**: `curl: (7) Failed to connect to localhost port 9998`

**Solutions**:
```bash
# Check if container is running
docker-compose ps tika

# View logs
docker-compose logs tika

# Restart Tika
docker-compose restart tika

# If not started, start it
docker-compose up -d tika
```

### Out of Memory Errors

**Problem**: Tika crashes or returns errors with large files

**Solution**: Increase memory in `docker-compose.yml`:
```yaml
tika:
  mem_limit: 4g  # Increase from 2g
```

Then restart:
```bash
docker-compose down tika
docker-compose up -d tika
```

### Extraction Taking Too Long

**Problem**: Large PDFs or scanned documents processing slowly

**Solutions**:
1. **Disable OCR** if not needed (faster):
   ```yaml
   tika:
     environment:
       - TIKA_CONFIG=/path/to/tika-config-no-ocr.xml
   ```

2. **Set timeout** in extraction script:
   ```bash
   curl --max-time 300 -T document.pdf http://localhost:9998/tika
   ```

3. **Skip large files**:
   ```bash
   # Only process files under 50MB
   find . -size -50M -name "*.pdf" -exec ./scripts/process-document.sh {} \;
   ```

### No Text Extracted

**Problem**: Tika returns empty text for some files

**Possible Causes**:
- **Scanned PDFs**: Need OCR (text in images)
- **Encrypted PDFs**: Password-protected
- **Corrupted files**: File is damaged
- **Unsupported format**: Very rare, but possible

**Solutions**:
```bash
# Check file type
curl -T problematic.pdf http://localhost:9998/detect/stream

# Get detailed metadata
curl -T problematic.pdf http://localhost:9998/meta -H "Accept: application/json" | jq

# Try with OCR enabled
curl -T scanned.pdf http://localhost:9998/tika \
  -H "Accept: text/plain" \
  -H "X-Tika-OCRLanguage: eng"
```

---

## 🔐 Security Considerations

### 1. Network Isolation

Keep Tika internal:
```yaml
tika:
  ports: []  # Remove external port mapping
  # Access only via docker network
```

Access via container name:
```bash
docker exec openwebui-meilisearch curl http://tika:9998/tika
```

### 2. File Upload Validation

Validate files before processing:
```bash
# Check file size
if [ $(stat -f%z "$FILE") -gt 104857600 ]; then
    echo "File too large (>100MB)"
    exit 1
fi

# Check file type
MIME=$(file -b --mime-type "$FILE")
if [[ ! "$MIME" =~ ^(application/pdf|application/msword)$ ]]; then
    echo "Unsupported file type: $MIME"
    exit 1
fi
```

### 3. Resource Limits

Always set memory limits:
```yaml
tika:
  mem_limit: 2g
  cpus: 2.0  # Limit CPU usage
```

---

## 📚 Advanced Features

### OCR (Optical Character Recognition)

Extract text from scanned documents:

```bash
# Enable OCR for scanned PDF
curl -T scanned.pdf http://localhost:9998/tika \
  -H "Accept: text/plain" \
  -H "X-Tika-OCRLanguage: eng+fra"  # English + French
```

### Language Detection

Detect document language:

```bash
curl -T document.pdf http://localhost:9998/language/string
```

### Custom Parsing

Use Tika's recursive metadata extractor:

```bash
# Get all embedded objects and metadata
curl -T document.pdf http://localhost:9998/rmeta \
  -H "Accept: application/json" | jq
```

---

## 🎯 Real-World Examples

### Example 1: Index Company Documentation

```bash
#!/bin/bash
# index-company-docs.sh

# Process HR documents
./scripts/process-document.sh /company/hr/policies/

# Process technical docs
./scripts/process-document.sh /company/tech/manuals/

# Process contracts
./scripts/process-document.sh /company/legal/contracts/

echo "✓ All company documents indexed!"
```

### Example 2: Research Paper Library

```bash
# Index all PDFs from research directory
find ~/Research -name "*.pdf" | while read PDF; do
    echo "Processing: $(basename "$PDF")"
    ./scripts/process-document.sh "$PDF"
    sleep 1  # Rate limiting
done
```

### Example 3: Email Archive Search

```bash
# Export emails to EML format, then process
./scripts/process-document.sh ~/email-archive/*.eml
```

---

## 📊 Monitoring & Metrics

### Check Processing Stats

```bash
# View Tika logs
docker-compose logs --tail=100 tika

# Check Meilisearch index stats
curl -H "Authorization: Bearer $MEILI_MASTER_KEY" \
  http://localhost:7700/indexes/openwebui_data/stats
```

### Monitor Resource Usage

```bash
# Check Tika memory usage
docker stats openwebui-tika --no-stream

# Expected output:
# CONTAINER    CPU %    MEM USAGE / LIMIT    MEM %
# openwebui-tika    2.45%    512MB / 2GB    25.6%
```

---

## 🆘 Getting Help

- **Tika Documentation**: https://tika.apache.org/
- **Supported Formats**: https://tika.apache.org/formats.html
- **API Documentation**: https://tika.apache.org/2.9.1/api/
- **Docker Image**: https://hub.docker.com/r/apache/tika

---

## ✨ Next Steps

1. **Start Tika**: `docker-compose up -d tika`
2. **Process documents**: `./scripts/process-document.sh /your/docs/`
3. **Search in OpenWebUI**: Ask "Search for [topic]"
4. **Automate**: Set up folder watching for automatic indexing

Your documents are now searchable! 🎉
