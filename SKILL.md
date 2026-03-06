---
name: wechat-article-publisher
description: |
  Publish Markdown articles to WeChat Official Account drafts. Use when user wants to:
  - Publish/upload articles to WeChat Official Account (微信公众号)
  - Convert Markdown to WeChat format with code highlighting and themes
  - Automate WeChat content publishing workflow
  - Save drafts to WeChat backend for review before publishing

  Works with NanoClaw, Claude Code, OpenClaw, and Codex. Requires wenyan-cli and WeChat Official Account credentials.
compatibility:
  - Node.js >= 14
  - npm or yarn
  - WeChat Official Account with API access
---

# WeChat Publisher Skill

Publish Markdown articles directly to WeChat Official Account drafts with one command.

## When to Use This Skill

Use this skill when the user wants to:
- Publish a Markdown article to their WeChat Official Account
- Convert technical content with code blocks to WeChat format
- Automate the WeChat publishing workflow
- Save articles to drafts for review before public release

## Prerequisites Check

Before proceeding, verify:

1. **wenyan-cli installed**: Run `wenyan --version` to check
   - If not installed: `npm install -g @wenyan-md/cli`

2. **WeChat credentials available**: User needs:
   - AppID (from mp.weixin.qq.com → Settings → Basic Config)
   - AppSecret (from same location)
   - Server IP in whitelist (add current machine's public IP)

3. **Article has required frontmatter**:
   ```markdown
   ---
   title: Article Title (required)
   cover: ./path/to/cover.jpg (required, 1080×864 recommended)
   ---
   ```

## Publishing Workflow

### Step 1: Verify Article Format

Check that the Markdown file has:
- Valid YAML frontmatter with `title` and `cover`
- Cover image exists (local path or URL)
- Content is properly formatted

If frontmatter is missing, add it:
```markdown
---
title: [Extract from first heading or ask user]
cover: [Use default or ask user for image path]
---

[Original content]
```

### Step 2: Set Environment Variables

Export WeChat credentials:
```bash
export WECHAT_APP_ID=wx_your_app_id
export WECHAT_APP_SECRET=your_app_secret
```

If user has proxy configured, also export:
```bash
export HTTP_PROXY=http://127.0.0.1:7897
export HTTPS_PROXY=http://127.0.0.1:7897
```

### Step 3: Publish to Drafts

Run the publish command:
```bash
wenyan publish -f article.md -t lapis
```

Available themes:
- `lapis` - Blue elegant (recommended for tech articles)
- `phycat` - Green fresh (blogs, essays)
- `default` - Classic simple
- `orange` - Orange vibrant
- `purple` - Purple mysterious

Available code highlight themes:
- `solarized-light`, `monokai`, `github`, `atom-one-dark`

Custom theme and highlight:
```bash
wenyan publish -f article.md -t lapis -c monokai
```

### Step 4: Verify Success

On success, you'll see:
```
发布成功，Media ID: [media_id]
```

Tell user to:
1. Visit https://mp.weixin.qq.com/
2. Go to 草稿箱 (Drafts)
3. Preview and publish the article

## Error Handling

### Error: IP not in whitelist

**Symptom**: `40164: invalid ip X.X.X.X, not in whitelist`

**Solution**:
1. Get current public IP: `curl -s ifconfig.me`
2. Tell user to add this IP to WeChat backend whitelist
3. Location: mp.weixin.qq.com → Settings → Basic Config → IP Whitelist

### Error: Cover image not found

**Symptom**: `下载图片失败 URL: [url]`

**Solution**:
1. Check if cover path is correct
2. If URL, ensure it's accessible
3. If local path, verify file exists
4. Fallback: Use a default cover image

### Error: Missing frontmatter

**Symptom**: `Error: 未能找到文章封面`

**Solution**: Add frontmatter to the Markdown file (see Step 1)

### Error: Network failure

**Symptom**: `fetch failed`

**Solution**:
1. Check internet connection
2. Try with proxy if available
3. Verify WeChat API is accessible

## Advanced Usage

### Batch Publishing

Publish multiple articles:
```bash
for file in articles/*.md; do
    wenyan publish -f "$file" -t lapis
    sleep 2  # Rate limiting
done
```

### Custom Cover Image

If article doesn't have a cover, create one or use default:
```bash
# Download a default cover
curl -o cover.jpg https://example.com/default-cover.jpg

# Update frontmatter
sed -i '1s/^/---\ntitle: Article Title\ncover: .\/cover.jpg\n---\n\n/' article.md
```

### Programmatic Publishing

For integration into workflows:
```bash
#!/bin/bash
ARTICLE=$1
THEME=${2:-lapis}

# Validate article
if [ ! -f "$ARTICLE" ]; then
    echo "Error: Article not found"
    exit 1
fi

# Check frontmatter
if ! grep -q "^---" "$ARTICLE"; then
    echo "Error: Missing frontmatter"
    exit 1
fi

# Publish
wenyan publish -f "$ARTICLE" -t "$THEME"
```

## Platform Compatibility

This skill works across:

- **NanoClaw**: Use in terminal with `claude` CLI
- **Claude Code**: Use with `/wechat-article-publisher` command
- **OpenClaw**: Use through agent tools
- **Codex**: Use through skill invocation

All platforms use the same underlying `wenyan-cli` tool, so the workflow is identical.

## Best Practices

1. **Always preview before publishing**: Articles go to drafts first, allowing review
2. **Use consistent themes**: Pick one theme for your account's brand
3. **Optimize cover images**: 1080×864 ratio works best on WeChat
4. **Test with sample article**: Verify setup with a test post first
5. **Keep credentials secure**: Never commit AppID/AppSecret to version control

## Troubleshooting Checklist

If publishing fails, check in order:

1. ✅ wenyan-cli installed (`wenyan --version`)
2. ✅ Credentials exported (`echo $WECHAT_APP_ID`)
3. ✅ IP in whitelist (check WeChat backend)
4. ✅ Article has frontmatter (`head -5 article.md`)
5. ✅ Cover image exists (`ls -la cover.jpg`)
6. ✅ Network accessible (`curl -I https://api.weixin.qq.com`)

## Example Session

```
User: Publish my article to WeChat
Assistant: I'll help you publish to WeChat Official Account.

First, let me check if wenyan-cli is installed...
[runs: wenyan --version]

Good, it's installed. Now I need your WeChat credentials.
Do you have your AppID and AppSecret ready?

User: Yes, AppID is wx123..., AppSecret is abc...Assistant: Great! Let me also get your current public IP to verify it's in the whitelist.
[runs: curl -s ifconfig.me]

Your IP is 119.2.243.58. Please confirm this IP is added to your WeChat backend whitelist at:
mp.weixin.qq.com → Settings → Basic Config → IP Whitelist

User: Yes, it's added.