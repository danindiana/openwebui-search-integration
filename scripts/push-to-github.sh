#!/bin/bash
# Script to push repository to GitHub

echo "╔══════════════════════════════════════════════════════════════╗"
echo "║          GitHub Repository Setup & Push Script              ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""

# Check if we're in a git repository
if [ ! -d .git ]; then
    echo "❌ Error: Not in a git repository"
    exit 1
fi

# Check if remote already exists
if git remote get-url origin &>/dev/null; then
    echo "✅ Remote 'origin' already configured:"
    git remote get-url origin
    echo ""
    read -p "Push to this remote? (y/n): " CONFIRM
    if [ "$CONFIRM" != "y" ]; then
        echo "Aborted."
        exit 0
    fi
else
    echo "📝 No remote configured. Let's set one up!"
    echo ""
    echo "First, create a new repository on GitHub:"
    echo "  1. Go to https://github.com/new"
    echo "  2. Name: openwebui-search-integration"
    echo "  3. Description: Production-ready Meilisearch backend for OpenWebUI"
    echo "  4. Make it Public"
    echo "  5. DO NOT initialize with README, license, or .gitignore"
    echo ""
    read -p "Enter your GitHub username: " USERNAME
    
    if [ -z "$USERNAME" ]; then
        echo "❌ Username cannot be empty"
        exit 1
    fi
    
    REPO_URL="https://github.com/${USERNAME}/openwebui-search-integration.git"
    
    echo ""
    echo "Will add remote: $REPO_URL"
    read -p "Is this correct? (y/n): " CONFIRM
    
    if [ "$CONFIRM" != "y" ]; then
        echo "Aborted."
        exit 0
    fi
    
    git remote add origin "$REPO_URL"
    echo "✅ Remote added"
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Final Security Check"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Check for .env files
if git ls-files | grep -q "^\.env$"; then
    echo "❌ ERROR: .env file is tracked in git!"
    echo "   Run: git rm --cached .env"
    exit 1
fi

if git ls-files | grep -q "^\.env\.secret$"; then
    echo "❌ ERROR: .env.secret file is tracked in git!"
    echo "   Run: git rm --cached .env.secret"
    exit 1
fi

echo "✅ No .env files in git"

# Check docker-compose.yml
if git show HEAD:docker-compose.yml | grep -q "MEILI_MASTER_KEY=.\{32,\}"; then
    if ! git show HEAD:docker-compose.yml | grep -q '\${MEILI_MASTER_KEY'; then
        echo "❌ ERROR: Hardcoded key detected in docker-compose.yml"
        exit 1
    fi
fi

echo "✅ No hardcoded secrets in docker-compose.yml"

# Show what will be pushed
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Ready to Push"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "Branch: $(git branch --show-current)"
echo "Commits to push: $(git log --oneline | wc -l)"
echo "Files: $(git ls-files | wc -l)"
echo ""

read -p "Push to GitHub now? (y/n): " PUSH_CONFIRM

if [ "$PUSH_CONFIRM" != "y" ]; then
    echo "Push cancelled."
    exit 0
fi

echo ""
echo "🚀 Pushing to GitHub..."
echo ""

# Push to GitHub
if git push -u origin $(git branch --show-current); then
    echo ""
    echo "╔══════════════════════════════════════════════════════════════╗"
    echo "║                                                              ║"
    echo "║            ✅ SUCCESSFULLY PUSHED TO GITHUB! ✅              ║"
    echo "║                                                              ║"
    echo "╚══════════════════════════════════════════════════════════════╝"
    echo ""
    echo "🎉 Your repository is now public!"
    echo ""
    echo "Next steps:"
    echo "  1. Visit your repository on GitHub"
    echo "  2. Add topics: openwebui, meilisearch, search, docker"
    echo "  3. Enable Discussions"
    echo "  4. Create a release (v1.0.0)"
    echo "  5. Share with the community!"
    echo ""
    
    REPO_URL=$(git remote get-url origin | sed 's/\.git$//')
    echo "Your repo: $REPO_URL"
else
    echo ""
    echo "❌ Push failed. Common issues:"
    echo "  - Repository doesn't exist on GitHub yet"
    echo "  - Authentication failed (check credentials)"
    echo "  - Branch protection rules"
    echo ""
    echo "Try:"
    echo "  git push -u origin $(git branch --show-current) --verbose"
    exit 1
fi
