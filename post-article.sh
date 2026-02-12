#!/bin/bash
#
# Post a .md file from source/_posts/ to remote Hexo blog
# Usage: ./post-article.sh <post-file> [deploy-method]
#   post-file:     e.g. Web-Game-Design-Learning-Path.md (required)
#   deploy-method: rsync | git (default: rsync)
#
# Example: ./post-article.sh Web-Game-Design-Learning-Path.md
#
# Optional: Set REMOTE_PATH if different from default:
#   export REMOTE_PATH="/var/www/html"
#

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Load credentials from .env (root, rootPass123@)
if [[ -f "${SCRIPT_DIR}/.env" ]]; then
    set -a
    source "${SCRIPT_DIR}/.env"
    set +a
fi

# Remote server (override by exporting before running)
REMOTE_USER="${REMOTE_USER:-root}"
REMOTE_HOST="${REMOTE_HOST:-82.156.237.95}"
export REMOTE_SERVER="${REMOTE_SERVER:-${REMOTE_USER}@${REMOTE_HOST}}"

POST_FILE="${1:?Usage: $0 <post-file> [deploy-method]
  Example: $0 Web-Game-Design-Learning-Path.md}"
# Ensure .md extension
[[ "$POST_FILE" == *.md ]] || POST_FILE="${POST_FILE}.md"
POST_PATH="${SCRIPT_DIR}/source/_posts/${POST_FILE}"

# Deploy method (second arg)
DEPLOY_METHOD="${2:-rsync}"

echo "=== Post ${POST_FILE} to Remote Hexo Blog ==="

# Check if post exists; create if not
if [[ ! -f "$POST_PATH" ]]; then
    POST_TITLE="${POST_FILE%.md}"
    echo "Creating ${POST_FILE}..."
    cd "$SCRIPT_DIR"
    hexo new post "$POST_TITLE"
    if [[ ! -f "$POST_PATH" ]]; then
        echo "Error: Failed to create post. Check that hexo is installed (npm install -g hexo-cli)."
        exit 1
    fi
    echo "Created source/_posts/${POST_FILE} - edit it before deploying if needed."
else
    echo "Found ${POST_FILE} in source/_posts/"
fi

# Derive article title from filename: My-Sample_Article -> My Sample Article
POST_TITLE="${POST_FILE%.md}"
POST_TITLE="${POST_TITLE//[-_]/ }"
echo "Setting article title: \"${POST_TITLE}\""

# Update frontmatter title in the post file (use | delimiter to avoid escaping slashes)
if grep -q '^title:' "$POST_PATH" 2>/dev/null; then
    sed "s|^title:.*|title: ${POST_TITLE}|" "$POST_PATH" > "${POST_PATH}.tmp" && mv "${POST_PATH}.tmp" "$POST_PATH"
fi

cd "$SCRIPT_DIR"

# Build
echo "Building Hexo..."
hexo clean && hexo generate

# Deploy
REMOTE_PATH="${REMOTE_PATH:-/var/www/nano-blog/public}"
if [[ "$DEPLOY_METHOD" == "rsync" ]]; then
    if [[ -z "${REMOTE_SERVER}" ]]; then
        echo "Error: Set REMOTE_SERVER (e.g. export REMOTE_SERVER=root@myRemoteIP)"
        exit 1
    fi
    echo "Deploying via rsync to ${REMOTE_SERVER}:${REMOTE_PATH}/"
    REMOTE_PARENT="$(dirname "${REMOTE_PATH}")"
    if [[ -n "${REMOTE_PASSWORD}" ]] && command -v sshpass &>/dev/null; then
        sshpass -p "${REMOTE_PASSWORD}" rsync -avz -e "ssh -o StrictHostKeyChecking=no" --delete --rsync-path="mkdir -p ${REMOTE_PARENT} && rsync" public/ "${REMOTE_SERVER}:${REMOTE_PATH}/"
    else
        rsync -avz --delete --rsync-path="mkdir -p ${REMOTE_PARENT} && rsync" public/ "${REMOTE_SERVER}:${REMOTE_PATH}/"
    fi
    echo "Done! Blog updated on remote server."

elif [[ "$DEPLOY_METHOD" == "git" ]]; then
    if [[ -z "${REMOTE_SERVER}" ]]; then
        echo "Error: Set REMOTE_SERVER (e.g. export REMOTE_SERVER=root@myRemoteIP)"
        exit 1
    fi
    echo "Pushing to GitHub..."
    git add .
    git commit -m "Post ${POST_FILE}: $(date '+%Y-%m-%d %H:%M')" || true
    git push origin main
    echo "Deploying to server..."
    if [[ -n "${REMOTE_PASSWORD}" ]] && command -v sshpass &>/dev/null; then
        sshpass -p "${REMOTE_PASSWORD}" ssh -o StrictHostKeyChecking=no "${REMOTE_SERVER}" "cd /var/www/nano-blog && git pull origin main && hexo clean && hexo generate && pm2 restart all"
    else
        ssh "${REMOTE_SERVER}" "cd /var/www/nano-blog && git pull origin main && hexo clean && hexo generate && pm2 restart all"
    fi
    echo "Done! Visit your blog."

else
    echo "Error: Unknown deploy method '$DEPLOY_METHOD'. Use 'rsync' or 'git'."
    exit 1
fi
