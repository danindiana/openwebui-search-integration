#!/bin/bash

# Document Processing Script
# Extracts text from documents using Tika and indexes them in Meilisearch

set -e

# Configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
TIKA_URL="http://localhost:9998"
MEILI_URL="http://localhost:7700"
INDEX_NAME="openwebui_data"

# Load master key from .env.secret
if [ -f "$PROJECT_DIR/.env.secret" ]; then
    source "$PROJECT_DIR/.env.secret"
elif [ -f "$PROJECT_DIR/.env" ]; then
    source "$PROJECT_DIR/.env"
else
    echo "❌ Error: No .env or .env.secret file found"
    exit 1
fi

if [ -z "$MEILI_MASTER_KEY" ]; then
    echo "❌ Error: MEILI_MASTER_KEY not set"
    exit 1
fi

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}ℹ${NC} $1"
}

print_success() {
    echo -e "${GREEN}✓${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

# Check if services are running
check_services() {
    print_status "Checking services..."
    
    # Check Tika
    if curl -sf "$TIKA_URL/tika" > /dev/null 2>&1; then
        print_success "Tika server is running"
    else
        print_error "Tika server is not responding at $TIKA_URL"
        echo "Run: docker-compose up -d tika"
        exit 1
    fi
    
    # Check Meilisearch
    if curl -sf "$MEILI_URL/health" > /dev/null 2>&1; then
        print_success "Meilisearch is running"
    else
        print_error "Meilisearch is not responding at $MEILI_URL"
        echo "Run: docker-compose up -d meilisearch"
        exit 1
    fi
}

# Extract text from document using Tika
extract_text() {
    local file_path="$1"
    local filename=$(basename "$file_path")
    
    print_status "Extracting text from: $filename"
    
    # Use Tika to extract text
    local extracted_text=$(curl -sf -T "$file_path" "$TIKA_URL/tika" -H "Accept: text/plain")
    
    if [ -z "$extracted_text" ]; then
        print_error "Failed to extract text from $filename"
        return 1
    fi
    
    # Get metadata
    local metadata=$(curl -sf -T "$file_path" "$TIKA_URL/meta" -H "Accept: application/json")
    
    # Extract content type from metadata
    local content_type=$(echo "$metadata" | grep -o '"Content-Type":"[^"]*"' | head -1 | cut -d'"' -f4 || echo "unknown")
    
    print_success "Extracted $(echo "$extracted_text" | wc -w) words"
    
    # Return JSON with extracted data
    echo "$extracted_text"
    echo "$content_type"
    echo "$metadata"
}

# Index document in Meilisearch
index_document() {
    local file_path="$1"
    local text_content="$2"
    local content_type="$3"
    local metadata="$4"
    
    local filename=$(basename "$file_path")
    local doc_id=$(echo -n "$file_path" | md5sum | cut -d' ' -f1)
    
    print_status "Indexing document: $filename"
    
    # Create JSON document
    local json_doc=$(cat <<EOF
{
  "id": "$doc_id",
  "title": "$filename",
  "content": $(echo "$text_content" | jq -Rs .),
  "file_path": "$file_path",
  "content_type": "$content_type",
  "indexed_at": "$(date -Iseconds)",
  "category": "document"
}
EOF
)
    
    # Index in Meilisearch
    local response=$(curl -sf -X POST "$MEILI_URL/indexes/$INDEX_NAME/documents" \
        -H "Content-Type: application/json" \
        -H "Authorization: Bearer $MEILI_MASTER_KEY" \
        -d "[$json_doc]")
    
    if [ $? -eq 0 ]; then
        print_success "Document indexed successfully (ID: $doc_id)"
        echo "$response" | jq -r '.taskUid' 2>/dev/null || echo ""
    else
        print_error "Failed to index document"
        return 1
    fi
}

# Process a single file
process_file() {
    local file_path="$1"
    
    if [ ! -f "$file_path" ]; then
        print_error "File not found: $file_path"
        return 1
    fi
    
    echo ""
    echo "═══════════════════════════════════════════════════════════"
    echo "Processing: $(basename "$file_path")"
    echo "═══════════════════════════════════════════════════════════"
    
    # Extract text and metadata
    local temp_file=$(mktemp)
    extract_text "$file_path" > "$temp_file"
    
    # Read extracted data
    local text_content=$(head -n 1 "$temp_file")
    local content_type=$(sed -n '2p' "$temp_file")
    local metadata=$(tail -n +3 "$temp_file")
    
    rm "$temp_file"
    
    if [ -z "$text_content" ]; then
        print_error "No text content extracted"
        return 1
    fi
    
    # Index the document
    index_document "$file_path" "$text_content" "$content_type" "$metadata"
    
    echo "═══════════════════════════════════════════════════════════"
}

# Process a directory
process_directory() {
    local dir_path="$1"
    local processed=0
    local failed=0
    
    print_status "Processing all documents in: $dir_path"
    
    # Find all supported document types
    while IFS= read -r -d '' file; do
        if process_file "$file"; then
            ((processed++))
        else
            ((failed++))
        fi
    done < <(find "$dir_path" -type f \( \
        -iname "*.pdf" -o \
        -iname "*.doc" -o -iname "*.docx" -o \
        -iname "*.xls" -o -iname "*.xlsx" -o \
        -iname "*.ppt" -o -iname "*.pptx" -o \
        -iname "*.odt" -o -iname "*.ods" -o -iname "*.odp" -o \
        -iname "*.txt" -o -iname "*.rtf" -o \
        -iname "*.html" -o -iname "*.htm" \
    \) -print0)
    
    echo ""
    echo "═══════════════════════════════════════════════════════════"
    echo "Summary:"
    echo "  Processed: $processed documents"
    echo "  Failed: $failed documents"
    echo "═══════════════════════════════════════════════════════════"
}

# Show usage
show_usage() {
    cat <<EOF
Document Processing Script - Extract and Index Documents

Usage:
  $0 <file-or-directory>
  $0 --help

Options:
  --help          Show this help message

Supported Formats:
  • PDF (.pdf)
  • Microsoft Office (.doc, .docx, .xls, .xlsx, .ppt, .pptx)
  • OpenOffice (.odt, .ods, .odp)
  • Text files (.txt, .rtf, .html, .htm)

Examples:
  # Process a single file
  $0 /path/to/document.pdf

  # Process all documents in a directory
  $0 /path/to/documents/

  # Process documents in the current directory
  $0 .

How it works:
  1. Extracts text from documents using Apache Tika
  2. Indexes extracted content in Meilisearch
  3. Makes documents searchable in OpenWebUI

Requirements:
  • Tika server running (http://localhost:9998)
  • Meilisearch running (http://localhost:7700)
  • MEILI_MASTER_KEY configured in .env

EOF
}

# Main script
main() {
    if [ $# -eq 0 ] || [ "$1" = "--help" ] || [ "$1" = "-h" ]; then
        show_usage
        exit 0
    fi
    
    local target="$1"
    
    echo "╔═══════════════════════════════════════════════════════════╗"
    echo "║     Document Processing & Indexing Pipeline              ║"
    echo "╚═══════════════════════════════════════════════════════════╝"
    echo ""
    
    # Check services
    check_services
    echo ""
    
    # Process target
    if [ -f "$target" ]; then
        process_file "$target"
    elif [ -d "$target" ]; then
        process_directory "$target"
    else
        print_error "Invalid target: $target"
        echo "Please provide a valid file or directory path"
        exit 1
    fi
    
    echo ""
    print_success "Processing complete!"
    echo ""
    echo "You can now search for these documents in OpenWebUI"
}

# Run main function
main "$@"
