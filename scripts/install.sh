#!/bin/bash
# Installation script for OpenWebUI Search Integration

set -e

echo "========================================="
echo "OpenWebUI Search Integration Installer"
echo "========================================="
echo ""

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    echo "⚠️  This script should be run with sudo for full installation"
    echo "   Some steps will be skipped"
    SKIP_SYSTEM=true
else
    SKIP_SYSTEM=false
fi

# Check dependencies
echo "Checking dependencies..."
MISSING_DEPS=()

if ! command -v curl &> /dev/null; then
    MISSING_DEPS+=("curl")
fi

if ! command -v systemctl &> /dev/null; then
    echo "⚠️  systemd not detected - service management will be limited"
fi

if [ ${#MISSING_DEPS[@]} -ne 0 ]; then
    echo "❌ Missing dependencies: ${MISSING_DEPS[*]}"
    echo "   Install with: sudo apt-get install ${MISSING_DEPS[*]}"
    exit 1
fi

echo "✓ All dependencies satisfied"
echo ""

# Configuration
echo "Configuration:"
read -p "Search backend type (meilisearch/elasticsearch/custom) [meilisearch]: " BACKEND
BACKEND=${BACKEND:-meilisearch}

read -p "Search service port [7700]: " PORT
PORT=${PORT:-7700}

read -p "Create systemd service? (y/n) [y]: " CREATE_SERVICE
CREATE_SERVICE=${CREATE_SERVICE:-y}

echo ""
echo "Installing with:"
echo "  Backend: $BACKEND"
echo "  Port: $PORT"
echo "  Systemd service: $CREATE_SERVICE"
echo ""

read -p "Continue? (y/n) [y]: " CONFIRM
CONFIRM=${CONFIRM:-y}

if [ "$CONFIRM" != "y" ]; then
    echo "Installation cancelled"
    exit 0
fi

echo ""
echo "Starting installation..."
echo ""

# Create config from example
echo "1. Creating configuration..."
if [ ! -f "../config/config.yml" ]; then
    cp ../config/config.example.yml ../config/config.yml
    echo "   ✓ Created config.yml from example"
    echo "   ⚠️  Please edit config.yml to set your master key!"
else
    echo "   ℹ️  config.yml already exists, skipping"
fi

# Install search backend
echo ""
echo "2. Search backend installation..."
if [ "$BACKEND" = "meilisearch" ]; then
    if command -v meilisearch &> /dev/null; then
        echo "   ✓ Meilisearch already installed"
    else
        echo "   Installing Meilisearch..."
        curl -L https://install.meilisearch.com | sh
        if [ "$SKIP_SYSTEM" = false ]; then
            sudo mv ./meilisearch /usr/local/bin/
            echo "   ✓ Meilisearch installed to /usr/local/bin/"
        else
            echo "   ⚠️  Please move meilisearch to /usr/local/bin/ manually with sudo"
        fi
    fi
fi

# Create system user and directories
if [ "$SKIP_SYSTEM" = false ]; then
    echo ""
    echo "3. Creating system user and directories..."
    
    if ! id -u meilisearch &>/dev/null; then
        sudo useradd -r -s /bin/false meilisearch
        echo "   ✓ Created meilisearch user"
    else
        echo "   ℹ️  User meilisearch already exists"
    fi
    
    sudo mkdir -p /var/lib/meilisearch/data
    sudo chown -R meilisearch:meilisearch /var/lib/meilisearch
    sudo mkdir -p /var/log/openwebui-search
    echo "   ✓ Created directories"
fi

# Install systemd service
if [ "$CREATE_SERVICE" = "y" ] && [ "$SKIP_SYSTEM" = false ]; then
    echo ""
    echo "4. Installing systemd service..."
    sudo cp ../services/search-backend.service /etc/systemd/system/
    sudo systemctl daemon-reload
    echo "   ✓ Service installed"
    
    read -p "   Start service now? (y/n) [y]: " START_NOW
    START_NOW=${START_NOW:-y}
    
    if [ "$START_NOW" = "y" ]; then
        sudo systemctl enable search-backend.service
        sudo systemctl start search-backend.service
        echo "   ✓ Service started and enabled"
        
        sleep 2
        if systemctl is-active --quiet search-backend.service; then
            echo "   ✅ Service is running!"
        else
            echo "   ❌ Service failed to start. Check logs with:"
            echo "      sudo journalctl -u search-backend.service -n 50"
        fi
    fi
fi

# Make scripts executable
echo ""
echo "5. Setting up scripts..."
chmod +x ../scripts/*.sh
echo "   ✓ Scripts are executable"

echo ""
echo "========================================="
echo "✅ Installation complete!"
echo "========================================="
echo ""
echo "Next steps:"
echo "1. Edit config.yml to set your master key"
echo "2. Run health check: ./health-check.sh"
echo "3. Test discovery: ./check-discovery.sh"
echo "4. Configure OpenWebUI to use the search backend"
echo ""
echo "Documentation: ../docs/SETUP_GUIDE.md"
echo ""
