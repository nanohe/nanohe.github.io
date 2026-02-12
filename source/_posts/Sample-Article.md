---
title: Sample Article - Hexo Deployment Test
date: 2025-02-12 10:00:00
tags:
  - Test
  - Hexo
  - Deployment
categories:
  - Meta
---

This is a **sample article** used to test the `post-sample-article.sh` script for deploying Hexo blog posts to a remote server.

## Purpose

Use this article when you want to verify that:

- Hexo build (`hexo clean && hexo generate`) works correctly
- Rsync or git deployment to the remote server succeeds
- The blog renders properly after deployment

## How to Test

### 1. Set the remote server

```bash
export REMOTE_SERVER="root@your-server-ip"
```

### 2. Run the script

```bash
# Deploy via rsync (default)
./post-sample-article.sh

# Or deploy via git
./post-sample-article.sh git
```

### 3. Verify

Visit your blog URL and confirm this sample article appears in the post list with the correct title and content.

## Expected Result

After a successful run, you should see:

- `Sample-Article.md` built into the static site
- Files synced to the remote server
- The article visible on your live blog

---

*This is a temporary test article. You can delete or replace it once deployment testing is complete.*
