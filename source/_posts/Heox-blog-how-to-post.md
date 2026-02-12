---
title: Hexo Blog - How to Post
date: 2026-02-12
tags:
  - Hexo
  - Blog
categories:
  - Tutorial
---

# Local macOS, Copy your built files directly to server

```bash
cd ~/nano-blog
hexo clean && hexo generate

# Sync public folder to server
rsync -avz --delete public/ root@myRemoteIP:/var/www/nano-blog/public/
```

## Where Each Needs rsync

| Your Mac (local) | Remote Server (CentOS) |
|------------------|-------------------------|
| rsync sends files → | rsync receives files |
| (already installed) | (needs to be installed) |

### macOS

rsync is already pre-installed on macOS. You don't need to do anything.

```bash
# Verify on your Mac
rsync --version
# rsync  version 2.6.9 ...  ✓ already there
```

### CentOS Server

rsync is not installed by default on CentOS, so you need to install it:

```bash
# Run this on your SERVER
dnf install rsync -y
```

### Command Order

**On Server (CentOS):**

```bash
dnf install rsync -y
```

**Then on Mac:**

```bash
rsync -avz --delete public/ root@myRemoteIP:/var/www/nano-blog/public/
```

You already installed rsync on the server earlier in our conversation, so it should be ready. Just run the rsync command from your Mac now!

---

Great, your blog is live! 🎉 Here's how to write and publish new articles:

## Workflow Overview

**Your Mac → Write Post → Push to GitHub → Pull on Server → Rebuild**

## Step 1: Create New Post (On Your Mac)

```bash
cd ~/nano-blog
hexo new post "My First Article"
```

This creates: `source/_posts/My-First-Article.md`

## Step 2: Edit the Post

Open the file in VS Code or any editor:

```bash
code source/_posts/My-First-Article.md
```

The file looks like this:

````markdown
---
title: My First Article
date: 2026-02-12 10:00:00
tags: 
  - Spring Boot
  - Java
categories:
  - Backend Development
---

Write your introduction here. This shows on the homepage.

<!-- more -->

## Everything below this line shows only on the full article page

Your detailed content here...

## Code Example
```java
@RestController
public class HelloController {
    @GetMapping("/hello")
    public String hello() {
        return "Hello World!";
    }
}
```

## Summary

Your conclusion here.
````

## Step 3: Preview Locally (Optional)

```bash
hexo clean && hexo generate
hexo server
# Visit http://localhost:4000 to preview
```

## Step 4: Push to GitHub

```bash
git add .
git commit -m "Add new article: My First Article"
git push origin main
```

## Step 5: Update Server

SSH into your server and pull the latest changes:

```bash
ssh root@myRemoteIP

cd /var/www/nano-blog
git pull origin main
hexo clean && hexo generate

# Restart PM2
pm2 restart all
```

## Automate Step 5 with a Script

To avoid manually SSHing every time, create a deploy script on your Mac:

```bash
# On your Mac, create deploy.sh in nano-blog folder
cat > ~/nano-blog/deploy.sh << 'EOF'
#!/bin/bash
echo "Pushing to GitHub..."
git add .
git commit -m "Update blog: $(date '+%Y-%m-%d %H:%M')"
git push origin main

echo "Deploying to server..."
ssh root@myRemoteIP "cd /var/www/nano-blog && git pull origin main && hexo clean && hexo generate && pm2 restart all"

echo "Done! Visit http://myRemoteIP:4000"
EOF

chmod +x ~/nano-blog/deploy.sh
```

Next time you write a post, just run:

```bash
cd ~/nano-blog
./deploy.sh
```

## Quick Reference: Useful Hexo Commands

```bash
hexo new post "Article Title"     # Create new post
hexo new page "about"             # Create new page
hexo generate                     # Build static files
hexo clean                        # Clear cache
hexo server                       # Local preview
hexo list post                    # List all posts
```

---

## Recommended: Use Nginx

Your blog config is correct. The problem is the default nginx.conf is also trying to use port 80 which is taken. Let's fix it:

### Step 1: Edit Main nginx.conf

```bash
vim /etc/nginx/nginx.conf
```

Find this section and comment it out:

```nginx
# Comment out or remove this entire default server block
# server {
#     listen       80;
#     listen       [::]:80;
#     server_name  _;
#     root         /usr/share/nginx/html;
#
#     include /etc/nginx/default.d/*.conf;
#
#     error_page 404 /404.html;
#     location = /404.html {
#     }
#
#     error_page 500 502 503 504 /50x.html;
#     location = /50x.html {
#     }
# }
```

### Step 2: Test and Start

```bash
nginx -t
systemctl start nginx
systemctl status nginx
```

### Step 3: Verify Port 4000 is Listening

```bash
ss -tlnp | grep :4000
```

Then visit http://myRemoteIP:4000 and your blog should be live!
