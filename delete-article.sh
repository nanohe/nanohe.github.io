#!/bin/bash
#
# Delete an article from the Hexo blog (moves to .archive/ with resources)
# Usage: ./delete-article.sh [article-path] [deploy-method]
#   article-path:  optional; e.g. /2026/02/12/Web-Game-Design-Learning-Path/ or Web-Game-Design-Learning-Path
#                  if omitted: interactive selection from post list
#   deploy-method: rsync | git (default: rsync)
#
# Examples:
#   ./delete-article.sh                           # Interactive: list posts, pick one to delete
#   ./delete-article.sh Web-Game-Design-Learning-Path
#   ./delete-article.sh /2026/02/12/hello-world/
#
# Optional: export REMOTE_PATH="/var/www/html"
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

# Parse args: [article-path] [deploy-method]
ARG1="${1:-}"
ARG2="${2:-}"
if [[ "$ARG1" == "rsync" || "$ARG1" == "git" ]]; then
    INPUT_PATH=""
    DEPLOY_METHOD="$ARG1"
else
    INPUT_PATH="$ARG1"
    DEPLOY_METHOD="${ARG2:-rsync}"
fi

POSTS_DIR="${SCRIPT_DIR}/source/_posts"
ARCHIVE_DIR="${SCRIPT_DIR}/.archive"
mkdir -p "$ARCHIVE_DIR"

# --- Item 4: Interactive mode when no article-path given ---
if [[ -z "$INPUT_PATH" ]]; then
    POSTS=("$POSTS_DIR"/*.md)
    if [[ ! -e "${POSTS[0]}" ]]; then
        echo "No posts found in source/_posts/"
        exit 1
    fi
    echo "=== Select article to delete ==="
    i=1
    for p in "${POSTS[@]}"; do
        echo "  $i) $(basename "$p" .md)"
        ((i++))
    done
    echo "  q) Quit"
    read -r -p "Enter number [1-$((i-1))] or q: " CHOICE
    if [[ "$CHOICE" == "q" || "$CHOICE" == "Q" || -z "$CHOICE" ]]; then
        echo "Cancelled."
        exit 0
    fi
    if [[ ! "$CHOICE" =~ ^[0-9]+$ ]] || (( CHOICE < 1 || CHOICE > ${#POSTS[@]} )); then
        echo "Invalid choice."
        exit 1
    fi
    INPUT_PATH="$(basename "${POSTS[$((CHOICE-1))]}" .md)"
fi

# Extract slug from path
SLUG="${INPUT_PATH}"
SLUG="${SLUG#'/'}"
SLUG="${SLUG%/}"
SLUG="${SLUG##*/}"

if [[ "$SLUG" == *.md ]]; then
    POST_FILE="${SLUG}"
else
    POST_FILE="${SLUG}.md"
fi
POST_PATH="${POSTS_DIR}/${POST_FILE}"

echo "=== Delete article: ${SLUG} ==="

# Check if post exists
if [[ ! -f "$POST_PATH" ]]; then
    echo "Error: Post not found at source/_posts/${POST_FILE}"
    exit 1
fi

# --- Item 2: Confirmation before delete ---
read -r -p "Delete \"${SLUG}\"? [y/N] " CONFIRM
if [[ ! "$CONFIRM" =~ ^[yY] ]]; then
    echo "Cancelled."
    exit 0
fi

# --- Item 3: Archive associated resource files (images etc.) ---
ARCHIVE_BASE="${POST_FILE%.md}"
ARCHIVE_FILE="${POST_FILE}"
if [[ -f "${ARCHIVE_DIR}/${ARCHIVE_FILE}" ]]; then
    ARCHIVE_FILE="${POST_FILE%.md}-$(date '+%Y%m%d%H%M%S').md"
    ARCHIVE_BASE="${ARCHIVE_FILE%.md}"
fi
ARCHIVE_FILES_DIR="${ARCHIVE_DIR}/${ARCHIVE_BASE}_files"
mkdir -p "$ARCHIVE_FILES_DIR"

# Hexo post_asset_folder: move folder source/_posts/My-Post/ if it exists
POST_ASSET_DIR="${POSTS_DIR}/${ARCHIVE_BASE}"
if [[ -d "$POST_ASSET_DIR" ]]; then
    echo "  Archiving post asset folder: ${ARCHIVE_BASE}/ -> .archive/${ARCHIVE_BASE}_files/"
    for f in "$POST_ASSET_DIR"/*; do
        [[ -e "$f" ]] && mv "$f" "$ARCHIVE_FILES_DIR/"
    done
    rmdir "$POST_ASSET_DIR" 2>/dev/null || true
fi

# Extract local image paths from markdown: ![](path) or [text](path) with image extensions
IMG_EXTS="png|jpg|jpeg|gif|webp|svg"
while IFS= read -r path; do
    [[ -z "$path" ]] && continue
    # Normalize: strip leading ./ or /
    path="${path#./}"
    path="${path#/}"
    # Hexo: /images/xxx -> source/images/xxx
    for base in "source" "source/images"; do
        cand="${SCRIPT_DIR}/${base}/${path}"
        if [[ -f "$cand" ]]; then
            dest="${ARCHIVE_FILES_DIR}/$(basename "$path")"
            if [[ -f "$dest" ]]; then
                dest="${ARCHIVE_FILES_DIR}/$(date '+%H%M%S')-$(basename "$path")"
            fi
            echo "  Archiving resource: $path -> .archive/${ARCHIVE_BASE}_files/"
            mv "$cand" "$dest"
            break
        fi
    done
done < <(grep -oE '!\[[^\]]*\]\([^)]+\)|\[[^\]]+\]\([^)]+\)' "$POST_PATH" 2>/dev/null | sed -E 's/.*\(([^)]+)\)/\1/; s/[?#].*//' | grep -iE "\.(${IMG_EXTS})$" || true)

# Move post to .archive/
echo "Moving source/_posts/${POST_FILE} -> .archive/${ARCHIVE_FILE}"
mv "$POST_PATH" "${ARCHIVE_DIR}/${ARCHIVE_FILE}"

# Remove _files dir if empty
rmdir "$ARCHIVE_FILES_DIR" 2>/dev/null || true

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
