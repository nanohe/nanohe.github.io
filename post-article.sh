#!/bin/bash
#
# Build and deploy Hexo blog to remote server
# Usage: ./post-article.sh [post-file] [deploy-method]
#   post-file:     optional, e.g. Web-Game-Design-Learning-Path.md (if omitted: build all & deploy)
#   deploy-method: rsync | git (default: rsync)
#
# Examples:
#   ./post-article.sh                           # Build all MD→HTML, rsync incremental deploy
#   ./post-article.sh git                       # Build all, deploy via git
#   ./post-article.sh Web-Game-Design-Learning-Path.md   # Create/update post, build & deploy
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

# Parse args: [post-file] [deploy-method]
# One arg: post file (.md) or deploy method (rsync|git)
# Two args: post file + deploy method
ARG1="${1:-}"
ARG2="${2:-}"
if [[ "$ARG1" == "rsync" || "$ARG1" == "git" ]]; then
    POST_FILE=""
    DEPLOY_METHOD="$ARG1"
elif [[ -n "$ARG2" && ("$ARG2" == "rsync" || "$ARG2" == "git") ]]; then
    POST_FILE="$ARG1"
    DEPLOY_METHOD="$ARG2"
else
    POST_FILE="$ARG1"
    DEPLOY_METHOD="${ARG2:-rsync}"
fi

# Normalize POST_FILE if provided
if [[ -n "$POST_FILE" ]]; then
    [[ "$POST_FILE" == *.md ]] || POST_FILE="${POST_FILE}.md"
    POST_PATH="${SCRIPT_DIR}/source/_posts/${POST_FILE}"
fi

echo "=== Build & Deploy Hexo Blog ==="

if [[ -n "$POST_FILE" ]]; then
    # Single-post mode: create/update post, set title
    echo "Post file: ${POST_FILE}"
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
    POST_TITLE="${POST_FILE%.md}"
    POST_TITLE="${POST_TITLE//[-_]/ }"
    echo "Setting article title: \"${POST_TITLE}\""
    if grep -q '^title:' "$POST_PATH" 2>/dev/null; then
        sed "s|^title:.*|title: ${POST_TITLE}|" "$POST_PATH" > "${POST_PATH}.tmp" && mv "${POST_PATH}.tmp" "$POST_PATH"
    fi
else
    echo "Building all posts (no specific file)."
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
    COMMIT_MSG="${POST_FILE:+Post ${POST_FILE}: }Deploy $(date '+%Y-%m-%d %H:%M')"
    git commit -m "$COMMIT_MSG" || true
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
