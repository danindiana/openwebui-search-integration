# ✅ Apache Tika Integration - COMPLETE!

## 🎉 Setup Complete!

Apache Tika is now integrated with your OpenWebUI search stack, enabling powerful document processing capabilities.

---

## 📋 What's Been Added

✅ **Apache Tika Server (v3.2.3)**
- Running on http://localhost:9998
- Healthy and responding
- 2GB memory limit configured
- Auto-restart enabled

✅ **Document Processing Script**
- `scripts/process-document.sh` created
- Automatic text extraction
- Automatic Meilisearch indexing
- Batch processing support

✅ **Comprehensive Documentation**
- `docs/TIKA_INTEGRATION.md` created
- API examples included
- Troubleshooting guide added
- Real-world use cases documented

✅ **Tested & Verified**
- Text extraction: ✓ Working
- Document indexing: ✓ Working
- Search integration: ✓ Working

---

## 🚀 Quick Start

### Process a Single Document

```bash
cd /home/smduck/programs/openwebui-search-integration_20251020_051251

# Process any supported document
./scripts/process-document.sh /path/to/document.pdf
```

### Process an Entire Directory

```bash
# Process all documents in a folder
./scripts/process-document.sh /path/to/documents/

# Process current directory
./scripts/process-document.sh .
```

---

## 📚 Supported Formats

Your system can now process **1000+ file formats**, including:

### Documents
✓ PDF (.pdf)  
✓ Microsoft Word (.doc, .docx)  
✓ Excel (.xls, .xlsx)  
✓ PowerPoint (.ppt, .pptx)  
✓ OpenOffice (.odt, .ods, .odp)  
✓ Rich Text (.rtf)  

### Text & Web
✓ Plain text (.txt)  
✓ HTML/XML (.html, .htm, .xml)  
✓ Markdown (.md)  
✓ CSV (.csv)  

### Email
✓ Email files (.eml, .msg)  
✓ Mailbox (.mbox)  

### Archives
✓ ZIP, TAR, GZ, 7Z, RAR  
*(Extracts and processes contents)*

---

## 🔧 Architecture

```
┌─────────────────┐
│   Documents     │
│ PDF/DOC/XLS/etc │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│  Apache Tika    │  ← Extracts text & metadata
│   Port 9998     │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│  Meilisearch    │  ← Indexes content
│   Port 7700     │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│   OpenWebUI     │  ← Search interface
│   Port 3000     │
└─────────────────┘
```

---

## 💡 Usage Examples

### Example 1: Index Your Documents Folder

```bash
# Process all documents in ~/Documents
./scripts/process-document.sh ~/Documents

# Output:
# ✓ Tika server is running
# ✓ Meilisearch is running
# ✓ Extracted 1234 words from file1.pdf
# ✓ Document indexed successfully
# ✓ Extracted 5678 words from file2.docx
# ✓ Document indexed successfully
# Summary: Processed 15 documents, Failed: 0
```

### Example 2: Process a Single PDF

```bash
./scripts/process-document.sh /path/to/report.pdf
```

### Example 3: Monitor Processing

```bash
# Process with progress display
find ~/Documents -name "*.pdf" | while read FILE; do
    echo "Processing: $(basename "$FILE")"
    ./scripts/process-document.sh "$FILE"
done
```

---

## 🎯 Real-World Use Cases

Now enabled on your system:

### 1. **Corporate Knowledge Base**
- Index company policies, manuals, procedures
- Search from OpenWebUI: "What's our vacation policy?"
- AI retrieves and answers from indexed documents

### 2. **Research Library**
- Process academic papers, research PDFs
- Search: "Find papers about machine learning"
- Get relevant excerpts from your collection

### 3. **Legal Document Archive**
- Index contracts, agreements, legal docs
- Search: "Show me contracts with Company X"
- Find specific clauses or terms

### 4. **Technical Documentation**
- Process API docs, manuals, guides
- Search: "How do I configure the database?"
- Get answers from your documentation

### 5. **Email Archive**
- Export emails to .eml format
- Process and make searchable
- Search: "Find emails about project X"

---

## 🔍 How to Search Your Documents

### From Command Line

```bash
# Search for documents
curl -X POST "http://localhost:7700/indexes/openwebui_data/search" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_MASTER_KEY" \
  --data-binary '{"q": "your search query"}'
```

### From OpenWebUI (After Admin Configuration)

1. Open a chat in OpenWebUI
2. Ask: "Search for documents about [topic]"
3. The AI will query your indexed documents
4. Get relevant results with excerpts

---

## 📊 Service Status

Check your services:

```bash
# View all services
docker-compose ps

# Expected:
# openwebui-meilisearch   Up (healthy)   0.0.0.0:7700->7700/tcp
# openwebui-tika          Up (healthy)   0.0.0.0:9998->9998/tcp
```

Check health:

```bash
# Tika health
curl http://localhost:9998/tika

# Meilisearch health
curl http://localhost:7700/health
```

---

## 🛠️ Management Commands

### Start/Stop Services

```bash
cd /home/smduck/programs/openwebui-search-integration_20251020_051251

# Start all services
docker-compose up -d

# Start only Tika
docker-compose up -d tika

# Stop Tika
docker-compose stop tika

# Restart Tika
docker-compose restart tika

# View logs
docker-compose logs -f tika
```

### Monitor Resources

```bash
# Check Tika memory usage
docker stats openwebui-tika --no-stream

# Expected: ~500MB-1GB depending on workload
```

---

## 🎨 Advanced Features

### Batch Processing with Progress

```bash
#!/bin/bash
# batch-process.sh

DOCS_DIR="$1"
TOTAL=$(find "$DOCS_DIR" -type f \( -name "*.pdf" -o -name "*.docx" \) | wc -l)
COUNT=0

find "$DOCS_DIR" -type f \( -name "*.pdf" -o -name "*.docx" \) | while read FILE; do
    ((COUNT++))
    echo "[$COUNT/$TOTAL] Processing: $(basename "$FILE")"
    ./scripts/process-document.sh "$FILE"
done

echo "✓ Processed $TOTAL documents!"
```

### Extract Metadata Only

```bash
# Get document metadata without indexing
curl -T document.pdf http://localhost:9998/meta \
  -H "Accept: application/json" | jq
```

### Detect File Type

```bash
# Identify unknown file types
curl -T unknown_file http://localhost:9998/detect/stream
```

---

## 🐛 Troubleshooting

### Issue: Tika Not Responding

**Solution:**
```bash
# Check logs
docker-compose logs tika

# Restart service
docker-compose restart tika
```

### Issue: Out of Memory

**Problem:** Large PDFs causing crashes

**Solution:** Increase memory in `docker-compose.yml`:
```yaml
tika:
  mem_limit: 4g  # Increase from 2g
```

Then:
```bash
docker-compose down tika
docker-compose up -d tika
```

### Issue: Extraction Failed

**Check file:**
```bash
# Verify file is readable
file /path/to/document.pdf

# Test extraction manually
curl -T document.pdf http://localhost:9998/tika -H "Accept: text/plain"
```

---

## 📖 Documentation

Full guides available:

- **Tika Integration**: `docs/TIKA_INTEGRATION.md` (comprehensive guide)
- **OpenWebUI Setup**: `docs/OPENWEBUI_INTEGRATION.md`
- **Architecture**: `docs/ARCHITECTURE.md`
- **Quick Start**: `QUICKSTART.md`

---

## 🎊 Next Steps

### 1. Process Your Documents

```bash
# Start with a test folder
./scripts/process-document.sh ~/Documents/test/

# Then process your full collection
./scripts/process-document.sh ~/Documents/
```

### 2. Configure OpenWebUI

Follow the instructions in `SEARCH_ENABLED.md` to configure the OpenWebUI admin panel.

### 3. Start Searching!

Once configured, ask OpenWebUI:
- "Search for documents about [topic]"
- "Find information about [subject]"
- "What documents mention [keyword]?"

### 4. Automate (Optional)

Set up a cron job or folder watcher to automatically process new documents:

```bash
# Add to crontab (process new docs daily at 2am)
0 2 * * * cd /home/smduck/programs/openwebui-search-integration_20251020_051251 && ./scripts/process-document.sh ~/Documents/ >> logs/processing.log 2>&1
```

---

## ✨ Success!

Your OpenWebUI now has enterprise-grade document processing capabilities!

**What You Can Do:**
✓ Process 1000+ document formats  
✓ Extract text automatically  
✓ Index in Meilisearch  
✓ Search from OpenWebUI  
✓ Build knowledge bases  
✓ Enable RAG workflows  

**Stack Status:**
- Meilisearch: ✓ Running (Port 7700)
- Tika: ✓ Running (Port 9998)
- OpenWebUI: ✓ Ready for configuration

---

*Last Updated: October 20, 2025*  
*Tika Version: 3.2.3*  
*Status: ✅ Production Ready*
