#!/bin/bash
#
# Post a .md file from source/_posts/ to remote Hexo blog
# Usage: ./post-sample-article.sh <post-file> [deploy-method]
#   post-file:     e.g. Web-Game-Design-Learning-Path.md (required)
#   deploy-method: rsync | git (default: rsync)
#
# Example: ./post-sample-article.sh Web-Game-Design-Learning-Path.md
#
# Optional: Set REMOTE_PATH if different from default:
#   export REMOTE_PATH="/var/www/html"
#

set -e

# Remote server (override by exporting before running)
export REMOTE_SERVER="${REMOTE_SERVER:-root@82.156.237.95}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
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
    rsync -avz --delete --rsync-path="mkdir -p ${REMOTE_PARENT} && rsync" public/ "${REMOTE_SERVER}:${REMOTE_PATH}/"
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
    ssh "${REMOTE_SERVER}" "cd /var/www/nano-blog && git pull origin main && hexo clean && hexo generate && pm2 restart all"
    echo "Done! Visit your blog."

else
    echo "Error: Unknown deploy method '$DEPLOY_METHOD'. Use 'rsync' or 'git'."
    exit 1
fi
