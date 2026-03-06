# WeChat Publisher Skill

Publish Markdown articles directly to WeChat Official Account drafts with one command.

## Overview

This skill enables AI assistants (NanoClaw, Claude Code, OpenClaw, Codex) to publish Markdown articles to WeChat Official Account drafts using `wenyan-cli`. It handles:

- Markdown to WeChat format conversion
- Code syntax highlighting with multiple themes
- Cover image processing
- Credential management
- Error handling and troubleshooting

## Quick Start

### Prerequisites

1. **WeChat Official Account** with API access
2. **Node.js** >= 14
3. **wenyan-cli** (will be installed automatically)

### Setup

1. Get your WeChat credentials:
   - Visit https://mp.weixin.qq.com/
   - Go to: 设置 (Settings) → 基本配置 (Basic Config)
   - Copy your AppID and AppSecret

2. Set environment variables:
   ```bash
   export WECHAT_APP_ID=wx_your_app_id
   export WECHAT_APP_SECRET=your_app_secret
   ```

3. Add your server's public IP to WeChat whitelist:
   ```bash
   curl -s ifconfig.me  # Get your IP
   ```
   Then add it in WeChat backend: Settings → Basic Config → IP Whitelist

### Usage

Just tell your AI assistant:

```
Publish my article.md to WeChat Official Account
```

The assistant will:
1. Check prerequisites (wenyan-cli, credentials, frontmatter)
2. Verify your IP is whitelisted
3. Publish the article to drafts
4. Provide next steps to review and publish

## Article Format

Your Markdown file must have frontmatter:

```markdown
---
title: Your Article Title
cover: ./path/to/cover.jpg
---

# Your Content

Your article content here...
```

**Required fields:**
- `title`: Article title
- `cover`: Cover image path (local or URL)

**Recommended cover specs:**
- Aspect ratio: 1080×864 (5:4)
- Format: JPG or PNG
- Size: < 2MB

## Themes

Available themes:
- `lapis` - Blue elegant (recommended for tech articles)
- `phycat` - Green fresh (blogs, essays)
- `default` - Classic simple
- `orange` - Orange vibrant
- `purple` - Purple mysterious

Code highlight themes:
- `solarized-light`, `monokai`, `github`, `atom-one-dark`

## Platform Compatibility

This skill works across:
- **NanoClaw** - Use in terminal with `claude` CLI
- **Claude Code** - Use with natural language commands
- **OpenClaw** - Use through agent tools
- **Codex** - Use through skill invocation

All platforms use the same `wenyan-cli` tool, so the workflow is identical.

## Files

```
wechat-article-publisher-skill/
├── SKILL.md                      # Main skill documentation
├── manifest.yaml                 # Skill metadata
├── README.md                     # This file
├── scripts/
│   └── publish.sh               # Helper script for manual publishing
├── references/
│   └── troubleshooting.md       # Detailed troubleshooting guide
└── evals/
    └── evals.json               # Test cases and evaluation criteria
```

## Manual Usage

You can also use the helper script directly:

```bash
# Basic usage
./scripts/publish.sh -f article.md

# With custom theme
./scripts/publish.sh -f article.md -t lapis

# With code highlighting
./scripts/publish.sh -f article.md -t lapis -c monokai
```

## Troubleshooting

Common issues and solutions:

### IP Not in Whitelist
```
Error: 40164: invalid ip X.X.X.X, not in whitelist
```
**Solution:** Add your IP to WeChat backend whitelist

### Cover Image Not Found
```
Error: 下载图片失败 URL: [url]
```
**Solution:** Verify cover image path is correct and file exists

### Missing Frontmatter
```
Error: 未能找到文章封面
```
**Solution:** Add frontmatter with title and cover to your article

For detailed troubleshooting, see [references/troubleshooting.md](references/troubleshooting.md)

## Best Practices

1. **Always preview before publishing** - Articles go to drafts first
2. **Use consistent themes** - Pick one theme for your account's brand
3. **Optimize cover images** - 1080×864 ratio works best
4. **Test with sample article** - Verify setup with a test post first
5. **Keep credentials secure** - Never commit AppID/AppSecret to version control

## Contributing

Found an issue or have a suggestion? Open an issue or PR on GitHub.

## License

MIT
