# User Guide

## Nano Dev Blog

**Blog URL:** http://82.156.237.95:4000/

---

## Post Article (`post-article.sh`)

### 编辑与预览

在 Cursor 中新建、编辑文章：

```
/Users/nanohe/nano-blog/source/_posts/My-Article-Title.md
```

### 发布命令

```bash
./post-article.sh                           # 无参数：全量生成 + rsync 增量部署
./post-article.sh git                       # 全量生成 + git 部署
./post-article.sh hello-world               # 指定文章（新建则创建，再生成并部署）
./post-article.sh hello-world git           # 指定文章 + git 部署
```

### 脚本逻辑

| 步骤 | 行为 |
|------|------|
| 1 | 若有 `post-file` 参数：检查 `source/_posts/<file>.md`，不存在则 `hexo new post` 创建；根据文件名更新 frontmatter 的 `title` |
| 2 | `hexo clean && hexo generate`：全量将 MD 转成 HTML（Hexo 不支持单篇增量生成） |
| 3 | **rsync**：同步 `public/` 到远程，只传输变更文件；`--delete` 保证远程与本地一致 |
| 4 | **git**：`git push` 后 SSH 到远程执行 `git pull && hexo generate` |

### 环境变量

- `.env` 中配置 `REMOTE_USER`、`REMOTE_HOST`、`REMOTE_PASSWORD`（可选，用于 sshpass）
- `REMOTE_PATH` 默认 `/var/www/nano-blog/public`

---

---

## Comments (lowdb)

Comments are stored in `data/comments.json` using lowdb.

### Local development

```bash
# Terminal 1: Hexo server
npm run server

# Terminal 2: Comments API
npm run comments-api
```

Or run both: `npm run dev`

### Production

1. Run the comments API on your server (e.g. via pm2):
   ```bash
   pm2 start server/comments-api.mjs --name comments-api
   pm2 save
   ```

2. **Nginx proxy** (recommended): Add this inside your `server { }` block so `/api` proxies to the comments API. No need to expose port 4001.
   ```nginx
   location /api/ {
       proxy_pass http://127.0.0.1:4001;
       proxy_http_version 1.1;
       proxy_set_header Host $host;
       proxy_set_header X-Real-IP $remote_addr;
       proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
   }
   ```

3. Set `api_url` in `_config.yml` to your blog's public URL (same origin, no extra port):
   ```yaml
   comments_lowdb:
     enable: true
     api_url: "http://82.156.237.95:4000"   # or "http://82.156.237.95" if on port 80
   ```

4. Rebuild and reload:
   ```bash
   hexo clean && hexo generate
   sudo systemctl reload nginx
   ```

---

## Delete Article (`delete-article.sh`)

### 删除命令

```bash
./delete-article.sh                        # 无参数：交互式列出文章，输入序号选择
./delete-article.sh git                     # 交互式 + git 部署
./delete-article.sh hello-world             # 指定文章
./delete-article.sh /2026/02/12/hello-world/   # 完整 URL 路径亦可
```

### 脚本逻辑

| 步骤 | 行为 |
|------|------|
| 1 | **无参数时**：列出 `source/_posts/` 中所有 .md，输入序号或 `q` 取消 |
| 2 | **删除前确认**：`Delete "xxx"? [y/N]`，输入 `y` 才继续 |
| 3 | **归档资源**：将 `source/_posts/<slug>/`（post_asset_folder）及 Markdown 中引用的 `source/images/` 图片一并移到 `.archive/<slug>_files/` |
| 4 | **归档文章**：将 `source/_posts/<slug>.md` 移到 `.archive/`（若已存在同名则加时间戳） |
| 5 | `hexo clean && hexo generate` + rsync 或 git 部署 |

### 归档目录结构

```
.archive/
├── hello-world.md              # 文章本体
└── hello-world_files/          # 配套资源（若存在）
    └── screenshot.png
```

### 部署方式

- **rsync**（默认）：增量同步 `public/` 到远程，`--delete` 移除远程多余文件
- **git**：提交删除变更并 push，远程 `git pull && hexo generate`

---

## 静态资源（图片）

- 图片建议放在 `source/images/`，引用示例：`![](/images/your-image.png)`
- 删除文章时，`delete-article.sh` 会扫描 Markdown 中的本地图片引用并一并归档
