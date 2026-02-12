---
title: Hexo blog setup guide
date: 2025-02-12
tags:
  - Hexo
  - Blog
  - GitHub Pages
categories:
  - Setup
---

## Option 1: Hexo Setup (Easiest Start)

### 1. Local Setup

```bash
# Install Hexo CLI
npm install -g hexo-cli

# Create blog project
hexo init my-blog
cd my-blog
npm install

# Install useful plugins
npm install hexo-deployer-git --save
npm install hexo-renderer-markdown-it --save
npm install hexo-generator-search --save
```

### 2. Configure _config.yml

```yaml
# Site
title: Nano's Dev Blog
subtitle: 'Software Development Notes'
description: 'Full-stack development, Spring Boot, Node.js & Game Dev'
keywords: software, spring boot, nodejs, game development
author: Nano
language: en
timezone: 'Asia/Shanghai'

# URL
url: https://yourusername.github.io
root: /

# Deployment
deploy:
  type: git
  repo: https://github.com/yourusername/yourusername.github.io.git
  branch: main
```

### 3. Create GitHub Repository

```bash
# Create a repository named: yourusername.github.io
# Replace 'yourusername' with your actual GitHub username
```

### 4. Deploy Configuration

Create `.github/workflows/deploy.yml`:

```yaml
name: Deploy Hexo to GitHub Pages

on:
  push:
    branches:
      - main

jobs:
  build-and-deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
        with:
          submodules: true

      - name: Setup Node.js
        uses: actions/setup-node@v3
        with:
          node-version: '18'

      - name: Install Dependencies
        run: npm ci

      - name: Build
        run: npm run build

      - name: Deploy
        uses: peaceiris/actions-gh-pages@v3
        with:
          github_token: ${{ secrets.GITHUB_TOKEN }}
          publish_dir: ./public
```

### 5. Writing Posts

```bash
# Create new post
hexo new post "My First Post"

# File created at: source/_posts/My-First-Post.md
```

Example post with front matter:

```markdown
---
title: Spring Boot RBAC Authentication Implementation
date: 2025-02-11 10:00:00
tags: 
  - Spring Boot
  - Authentication
  - Java
categories:
  - Backend Development
---

Your content here...

<!-- more -->

Detailed content after the break...
```

### 6. Local Preview

```bash
hexo server
# Visit: http://localhost:4000
```

### 7. Deploy

```bash
git add .
git commit -m "Initial blog setup"
git push origin main
```
