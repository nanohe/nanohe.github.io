#!/bin/bash
#
# Delete an article from the Hexo blog by its URL path
# Usage: ./delete-article.sh <article-path> [deploy-method]
#   article-path:  e.g. /2026/02/12/Web-Game-Design-Learning-Path/ or Web-Game-Design-Learning-Path (required)
#   deploy-method: rsync | git (default: rsync)
#
# Example: ./delete-article.sh /2026/02/12/Web-Game-Design-Learning-Path/
# Example: ./delete-article.sh Web-Game-Design-Learning-Path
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

INPUT_PATH="${1:?Usage: $0 <article-path> [deploy-method]
  Example: $0 /2026/02/12/Web-Game-Design-Learning-Path/
  Example: $0 Web-Game-Design-Learning-Path}"

# Extract slug from path (e.g. /2026/02/12/Web-Game-Design-Learning-Path/ -> Web-Game-Design-Learning-Path)
SLUG="${INPUT_PATH}"
SLUG="${SLUG#'/'}"           # strip leading /
SLUG="${SLUG%/}"             # strip trailing /
SLUG="${SLUG##*/}"           # take last path component (e.g. 2026/02/12/Web-Game-Design-Learning-Path -> Web-Game-Design-Learning-Path)

# Ensure .md extension for source file
if [[ "$SLUG" == *.md ]]; then
    POST_FILE="${SLUG}"
else
    POST_FILE="${SLUG}.md"
fi
POST_PATH="${SCRIPT_DIR}/source/_posts/${POST_FILE}"

# Deploy method (second arg)
DEPLOY_METHOD="${2:-rsync}"

echo "=== Delete article: ${SLUG} ==="

# Check if post exists
if [[ ! -f "$POST_PATH" ]]; then
    echo "Error: Post not found at source/_posts/${POST_FILE}"
    echo "  Make sure the path or slug is correct."
    exit 1
fi

echo "Removing source/_posts/${POST_FILE}..."
rm -f "$POST_PATH"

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
    echo "Done! Article removed from remote server."

elif [[ "$DEPLOY_METHOD" == "git" ]]; then
    if [[ -z "${REMOTE_SERVER}" ]]; then
        echo "Error: Set REMOTE_SERVER (e.g. export REMOTE_SERVER=root@myRemoteIP)"
        exit 1
    fi
    echo "Pushing to GitHub..."
    git add .
    git commit -m "Delete article ${SLUG}: $(date '+%Y-%m-%d %H:%M')" || true
    git push origin main
    echo "Deploying to server..."
    if [[ -n "${REMOTE_PASSWORD}" ]] && command -v sshpass &>/dev/null; then
        sshpass -p "${REMOTE_PASSWORD}" ssh -o StrictHostKeyChecking=no "${REMOTE_SERVER}" "cd /var/www/nano-blog && git pull origin main && hexo clean && hexo generate && pm2 restart all"
    else
        ssh "${REMOTE_SERVER}" "cd /var/www/nano-blog && git pull origin main && hexo clean && hexo generate && pm2 restart all"
    fi
    echo "Done! Article removed from blog."

else
    echo "Error: Unknown deploy method '$DEPLOY_METHOD'. Use 'rsync' or 'git'."
    exit 1
fi
