#!/bin/bash
# Helper script for publishing Markdown articles to WeChat Official Account

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Default values
THEME="lapis"
CODE_THEME=""
ARTICLE=""

# Usage function
usage() {
    echo "Usage: $0 -f <article.md> [-t theme] [-c code_theme]"
    echo ""
    echo "Options:"
    echo "  -f    Article file (required)"
    echo "  -t    Theme (default: lapis)"
    echo "        Available: lapis, phycat, default, orange, purple"
    echo "  -c    Code highlight theme (optional)"
    echo "        Available: solarized-light, monokai, github, atom-one-dark"
    echo ""
    echo "Environment variables required:"
    echo "  WECHAT_APP_ID      - WeChat Official Account App ID"
    echo "  WECHAT_APP_SECRET  - WeChat Official Account App Secret"
    echo ""
    echo "Optional environment variables:"
    echo "  HTTP_PROXY         - HTTP proxy URL"
    echo "  HTTPS_PROXY        - HTTPS proxy URL"
    exit 1
}

# Parse arguments
while getopts "f:t:c:h" opt; do
    case $opt in
        f) ARTICLE="$OPTARG" ;;
        t) THEME="$OPTARG" ;;
        c) CODE_THEME="$OPTARG" ;;
        h) usage ;;
        *) usage ;;
    esac
done

# Validate required arguments
if [ -z "$ARTICLE" ]; then
    echo -e "${RED}Error: Article file is required${NC}"
    usage
fi

if [ ! -f "$ARTICLE" ]; then
    echo -e "${RED}Error: Article file not found: $ARTICLE${NC}"
    exit 1
fi

# Check wenyan-cli installation
if ! command -v wenyan &> /dev/null; then
    echo -e "${YELLOW}wenyan-cli not found. Installing...${NC}"
    npm install -g @wenyan-md/cli
fi

# Check environment variables
if [ -z "$WECHAT_APP_ID" ] || [ -z "$WECHAT_APP_SECRET" ]; then
    echo -e "${RED}Error: WECHAT_APP_ID and WECHAT_APP_SECRET must be set${NC}"
    echo ""
    echo "Export them in your shell:"
    echo "  export WECHAT_APP_ID=wx_your_app_id"
    echo "  export WECHAT_APP_SECRET=your_app_secret"
    exit 1
fi

# Check article frontmatter
if ! grep -q "^---" "$ARTICLE"; then
    echo -e "${RED}Error: Article missing frontmatter${NC}"
    echo ""
    echo "Add frontmatter to your article:"
    echo "---"
    echo "title: Your Article Title"
    echo "cover: ./path/to/cover.jpg"
    echo "---"
    exit 1
fi

# Check for title and cover
if ! grep -q "^title:" "$ARTICLE"; then
    echo -e "${RED}Error: Article missing 'title' in frontmatter${NC}"
    exit 1
fi

if ! grep -q "^cover:" "$ARTICLE"; then
    echo -e "${RED}Error: Article missing 'cover' in frontmatter${NC}"
    exit 1
fi

# Get current public IP
echo -e "${YELLOW}Checking public IP...${NC}"
PUBLIC_IP=$(curl -s ifconfig.me || echo "unknown")
echo -e "Your public IP: ${GREEN}$PUBLIC_IP${NC}"
echo -e "${YELLOW}Ensure this IP is in your WeChat backend whitelist${NC}"
echo ""

# Build wenyan command
CMD="wenyan publish -f \"$ARTICLE\" -t \"$THEME\""
if [ -n "$CODE_THEME" ]; then
    CMD="$CMD -c \"$CODE_THEME\""
fi

# Publish
echo -e "${YELLOW}Publishing article...${NC}"
echo -e "Theme: ${GREEN}$THEME${NC}"
if [ -n "$CODE_THEME" ]; then
    echo -e "Code theme: ${GREEN}$CODE_THEME${NC}"
fi
echo ""

eval $CMD

if [ $? -eq 0 ]; then
    echo ""
    echo -e "${GREEN}✓ Article published successfully!${NC}"
    echo ""
    echo "Next steps:"
    echo "1. Visit https://mp.weixin.qq.com/"
    echo "2. Go to 草稿箱 (Drafts)"
    echo "3. Preview and publish your article"
else
    echo ""
    echo -e "${RED}✗ Publishing failed${NC}"
    echo ""
    echo "Common issues:"
    echo "- IP not in whitelist (add $PUBLIC_IP to mp.weixin.qq.com)"
    echo "- Cover image not accessible"
    echo "- Invalid credentials"
    echo "- Network connectivity issues"
    exit 1
fi
