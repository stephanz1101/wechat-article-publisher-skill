# WeChat Publisher Troubleshooting Guide

This guide covers common issues when publishing articles to WeChat Official Account using wenyan-cli.

## Error: IP Not in Whitelist

**Symptom:**
```
40164: invalid ip X.X.X.X, not in whitelist
```

**Cause:**
Your server's public IP address is not registered in the WeChat Official Account backend whitelist.

**Solution:**

1. Get your current public IP:
   ```bash
   curl -s ifconfig.me
   ```

2. If using a proxy, your outbound IP might be different. Check with:
   ```bash
   curl -s --proxy $HTTP_PROXY ifconfig.me
   ```

3. Add the IP to WeChat backend:
   - Visit https://mp.weixin.qq.com/
   - Go to: 设置 (Settings) → 基本配置 (Basic Config)
   - Find: IP白名单 (IP Whitelist)
   - Add your IP address
   - Save changes

4. Wait 1-2 minutes for the whitelist to take effect

**Note:** If your IP changes frequently (dynamic IP), you may need to update the whitelist regularly or use a static IP/VPS.

## Error: Cover Image Not Found

**Symptom:**
```
下载图片失败 URL: [url]
Error: 未能找到文章封面
```

**Cause:**
The cover image specified in frontmatter cannot be accessed or downloaded.

**Common Scenarios:**

### 1. Local File Path Issues

**Problem:** Relative path is incorrect
```yaml
cover: ./images/cover.jpg  # File doesn't exist
```

**Solution:** Verify the file exists relative to the article:
```bash
ls -la ./images/cover.jpg
```

### 2. URL Not Accessible

**Problem:** Remote URL is blocked or requires authentication
```yaml
cover: https://example.com/private/image.jpg
```

**Solution:**
- Test URL accessibility: `curl -I <url>`
- Use publicly accessible URLs
- Consider hosting images on CDN or image hosting services

### 3. GitHub Raw Content Issues

**Problem:** GitHub raw URLs may be blocked in some regions
```yaml
cover: https://raw.githubusercontent.com/user/repo/main/image.jpg
```

**Solution:**
- Download the image locally first
- Use a CDN mirror
- Host on image hosting services (imgur, cloudinary, etc.)

### 4. Missing Cover in Frontmatter

**Problem:** No cover field in frontmatter
```yaml
---
title: My Article
---
```

**Solution:** Add cover field:
```yaml
---
title: My Article
cover: ./cover.jpg
---
```

**Recommended Cover Specs:**
- Aspect ratio: 1080×864 (5:4)
- Format: JPG or PNG
- Size: < 2MB
- Resolution: High quality for mobile displays

## Error: Missing Frontmatter

**Symptom:**
```
Error: 未能找到文章封面
Error: Missing required field 'title'
```

**Cause:**
Article is missing YAML frontmatter or required fields.

**Solution:**

Add frontmatter at the top of your Markdown file:

```markdown
---
title: Your Article Title
cover: ./path/to/cover.jpg
---

# Your Article Content

...
```

**Required Fields:**
- `title`: Article title (string)
- `cover`: Cover image path or URL (string)

**Optional Fields:**
- `author`: Author name
- `digest`: Article summary/excerpt
- `content_source_url`: Original article URL

## Error: Network Failure

**Symptom:**
```
fetch failed
ECONNREFUSED
ETIMEDOUT
```

**Cause:**
Network connectivity issues or firewall blocking WeChat API.

**Solutions:**

### 1. Check Internet Connection
```bash
ping api.weixin.qq.com
```

### 2. Test WeChat API Accessibility
```bash
curl -I https://api.weixin.qq.com
```

### 3. Use Proxy (if needed)
```bash
export HTTP_PROXY=http://127.0.0.1:7897
export HTTPS_PROXY=http://127.0.0.1:7897
wenyan publish -f article.md -t lapis
```

### 4. Check Firewall Rules
Ensure outbound HTTPS (port 443) is allowed to:
- `api.weixin.qq.com`
- `mp.weixin.qq.com`

## Error: Invalid Credentials

**Symptom:**
```
40001: invalid credential
40013: invalid appid
```

**Cause:**
Incorrect AppID or AppSecret.

**Solution:**

1. Verify credentials in WeChat backend:
   - Visit https://mp.weixin.qq.com/
   - Go to: 设置 (Settings) → 基本配置 (Basic Config)
   - Check AppID and AppSecret

2. Ensure environment variables are set correctly:
   ```bash
   echo $WECHAT_APP_ID
   echo $WECHAT_APP_SECRET
   ```

3. Re-export with correct values:
   ```bash
   export WECHAT_APP_ID=wx_your_correct_app_id
   export WECHAT_APP_SECRET=your_correct_app_secret
   ```

4. Verify no extra spaces or quotes:
   ```bash
   # Wrong
   export WECHAT_APP_ID=" wx123456 "

   # Correct
   export WECHAT_APP_ID=wx123456
   ```

## Error: wenyan-cli Not Found

**Symptom:**
```bash
wenyan: command not found
```

**Cause:**
wenyan-cli is not installed or not in PATH.

**Solution:**

### Install Globally
```bash
npm install -g @wenyan-md/cli
```

### Verify Installation
```bash
wenyan --version
```

### If npm Global Path Not in PATH
```bash
# Find npm global bin path
npm config get prefix

# Add to PATH (add to ~/.zshrc or ~/.bashrc)
export PATH="$PATH:$(npm config get prefix)/bin"

# Reload shell
source ~/.zshrc  # or source ~/.bashrc
```

### Alternative: Use npx
```bash
npx @wenyan-md/cli publish -f article.md -t lapis
```

## Error: Rate Limiting

**Symptom:**
```
45009: api freq out of limit
```

**Cause:**
Too many API requests in a short time period.

**Solution:**

1. Add delays between batch publishes:
   ```bash
   for file in articles/*.md; do
       wenyan publish -f "$file" -t lapis
       sleep 5  # Wait 5 seconds between requests
   done
   ```

2. WeChat API limits:
   - Draft creation: ~100 requests/hour
   - Media upload: ~1000 requests/hour

3. If limit is reached, wait and retry later

## Debugging Tips

### Enable Verbose Logging

Check wenyan-cli logs for detailed error information:
```bash
wenyan publish -f article.md -t lapis --verbose
```

### Test with Minimal Article

Create a simple test article to isolate issues:

```markdown
---
title: Test Article
cover: https://via.placeholder.com/1080x864
---

# Test

This is a test article.
```

### Verify Each Component

1. **wenyan-cli installed:**
   ```bash
   wenyan --version
   ```

2. **Credentials set:**
   ```bash
   echo $WECHAT_APP_ID
   echo $WECHAT_APP_SECRET
   ```

3. **IP whitelisted:**
   ```bash
   curl -s ifconfig.me
   # Check this IP in WeChat backend
   ```

4. **Article has frontmatter:**
   ```bash
   head -10 article.md
   ```

5. **Cover image exists:**
   ```bash
   # For local files
   ls -la ./cover.jpg

   # For URLs
   curl -I <cover-url>
   ```

6. **Network accessible:**
   ```bash
   curl -I https://api.weixin.qq.com
   ```

### Check WeChat Backend Status

Sometimes WeChat's API may have temporary issues:
- Visit https://mp.weixin.qq.com/
- Check for any system notifications
- Try again after a few minutes

## Getting Help

If you're still stuck:

1. **Check wenyan-cli documentation:**
   - GitHub: https://github.com/wenyan-md/wenyan-cli
   - Issues: https://github.com/wenyan-md/wenyan-cli/issues

2. **WeChat Official Account documentation:**
   - Developer docs: https://developers.weixin.qq.com/doc/offiaccount/Getting_Started/Overview.html
   - Draft API: https://developers.weixin.qq.com/doc/offiaccount/Draft_Box/Add_draft.html

3. **Common support channels:**
   - NanoClaw Discord: https://discord.gg/VDdww8qS42
   - Claude Code community
   - WeChat developer forums

## Prevention Checklist

Before publishing, verify:

- [ ] wenyan-cli installed (`wenyan --version`)
- [ ] Credentials exported (`echo $WECHAT_APP_ID`)
- [ ] IP in whitelist (check WeChat backend)
- [ ] Article has frontmatter (`head -5 article.md`)
- [ ] Cover image exists and is accessible
- [ ] Network connection working (`ping api.weixin.qq.com`)
- [ ] No rate limiting (wait between batch publishes)

Following this checklist will prevent most common issues.
