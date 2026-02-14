# User Guide

## Nano Dev Blog

**Blog URL:** http://81.68.89.115:4000/

---

## Remote Server Setup (首次部署)

Complete checklist for setting up the blog on a new server (e.g. CentOS):

1. **Copy project** to `/var/www/nano-blog` (git clone or rsync).
2. **Install dependencies**: `npm install`
3. **Build static files**: `npx hexo clean && npx hexo generate`  
   (use `npx` — hexo is not installed globally)
4. **Install PM2**: `npm install -g pm2` then `pm2 startup`
5. **Start services**: `npm run pm2:start` then `pm2 save`
6. **Configure `.env`** on your local machine for rsync deploy (REMOTE_USER, REMOTE_HOST, etc.)

After setup, deploy from local: `./post-article.sh` (builds locally, rsyncs `public/` to server).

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
./post-article.sh hello-world               # 指定文章（新建则创建，再生成并部署）
```

### 脚本逻辑

| 步骤 | 行为 |
|------|------|
| 1 | 若有 `post-file` 参数：检查 `source/_posts/<file>.md`，不存在则 `hexo new post` 创建；根据文件名更新 frontmatter 的 `title` |
| 2 | `hexo clean && hexo generate`：全量将 MD 转成 HTML（Hexo 不支持单篇增量生成） |
| 3 | **rsync**：同步 `public/` 到远程，只传输变更文件；`--delete` 保证远程与本地一致 |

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

### Production (PM2)

Production runs both services under PM2:

| Service       | Port | Description        |
|---------------|------|--------------------|
| **Hexo blog** | 4000 | Static blog (Hexo server) |
| **Comments API** | 4001 | Comment storage (Express + lowdb) |

1. **First-time setup** – Install PM2 and enable startup (on CentOS/server):
   ```bash
   npm install -g pm2
   pm2 startup    # follow the printed command
   ```

2. **Before starting PM2** – Install dependencies and build (hexo is a local dependency, not global):
   ```bash
   cd /var/www/nano-blog
   npm install
   npx hexo clean && npx hexo generate   # use npx — hexo not in PATH
   ```
   > On remote server, `hexo` is not a global command. Always use `npx hexo` when running hexo manually.

3. **Start both services** – From the project root:
   ```bash
   npm run pm2:start
   pm2 save
   ```
   Or directly: `pm2 start ecosystem.config.cjs`

4. **Manage processes**:
   ```bash
   pm2 list              # view status
   npm run pm2:restart   # restart both after deploy
   npm run pm2:stop      # stop both
   ```

5. **Set `api_url`** in `_config.yml` – Use your blog's public URL:
   - If Nginx proxies `/api` to 4001: `api_url: "http://81.68.89.115:4000"` (same origin)
   - If ports 4000 and 4001 are exposed directly: `api_url: "http://81.68.89.115:4001"`

6. **Nginx proxy (optional)** – To serve blog and API from one port (e.g. 80), add inside `server { }`:
   ```nginx
   location / {
       proxy_pass http://127.0.0.1:4000;
       proxy_http_version 1.1;
       proxy_set_header Host $host;
       proxy_set_header X-Real-IP $remote_addr;
   }
   location /api/ {
       proxy_pass http://127.0.0.1:4001;
       proxy_http_version 1.1;
       proxy_set_header Host $host;
       proxy_set_header X-Real-IP $remote_addr;
       proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
   }
   ```

---

## Delete Article (`delete-article.sh`)

### 删除命令

```bash
./delete-article.sh                        # 无参数：交互式列出文章，输入序号选择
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
| 5 | `hexo clean && hexo generate` + rsync 部署 |

### 归档目录结构

```
.archive/
├── hello-world.md              # 文章本体
└── hello-world_files/          # 配套资源（若存在）
    └── screenshot.png
```

### 部署方式

- **rsync**：增量同步 `public/` 到远程，`--delete` 移除远程多余文件

---

## 静态资源（图片）

- 图片建议放在 `source/images/`，引用示例：`![](/images/your-image.png)`
- 删除文章时，`delete-article.sh` 会扫描 Markdown 中的本地图片引用并一并归档
