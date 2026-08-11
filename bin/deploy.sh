#!/usr/bin/env bash
# ==============================================================================
# Cross-Platform Deployment Script (Bash / Posix Shell / Linux / macOS / WSL)
# Deploys selected Grav directories or entire codebase to remote destination.
# Reads configuration from .env.deploy using rsync, local_sync, or FTP.
# ==============================================================================

set -e

# Resolve script directory and project root directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

ENV_FILE="${PROJECT_ROOT}/.env.deploy"

# Load environment configuration
if [ ! -f "${ENV_FILE}" ]; then
    echo "❌ Error: Configuration file '.env.deploy' not found at ${ENV_FILE}"
    echo "💡 Please copy '.env.deploy.example' to '.env.deploy' and set your server credentials."
    exit 1
fi

# Parse .env.deploy safely ignoring comments and blank lines
export $(grep -v '^#' "${ENV_FILE}" | grep -v '^\s*$' | xargs)

# Validate required variables
DEPLOY_METHOD="${DEPLOY_METHOD:-local_sync}"
DEPLOY_REMOTE_PATH="${DEPLOY_REMOTE_PATH:-}"

if [ -z "${DEPLOY_REMOTE_PATH}" ]; then
    echo "❌ Error: Missing required variable DEPLOY_REMOTE_PATH in .env.deploy"
    exit 1
fi

# Target selection (Accept CLI argument or prompt interactively)
TARGET_OPTION="${1:-}"

if [ -z "${TARGET_OPTION}" ]; then
    echo "======================================================================="
    echo "                 GRAV CMS DEPLOYMENT UTILITY                           "
    echo "======================================================================="
    echo "Select component to deploy to [${DEPLOY_REMOTE_PATH}]:"
    echo "  1) pages       - Deploy user/pages/"
    echo "  2) config      - Deploy user/config/"
    echo "  3) both        - Deploy user/pages/ AND user/config/"
    echo "  4) user        - Deploy complete user/ directory"
    echo "  5) all         - Deploy entire project (all files, excluding cache)"
    echo "  6) cancel      - Exit without deploying"
    echo "======================================================================="
    read -rp "Enter choice [1-6] (or name: pages|config|both|user|all): " USER_CHOICE

    case "${USER_CHOICE}" in
        1|pages) TARGET_OPTION="pages" ;;
        2|config) TARGET_OPTION="config" ;;
        3|both) TARGET_OPTION="both" ;;
        4|user) TARGET_OPTION="user" ;;
        5|all) TARGET_OPTION="all" ;;
        *) echo "Cancelled deployment."; exit 0 ;;
    esac
fi

# Define source and remote paths based on choice
LOCAL_PATHS=()
REMOTE_TARGETS=()

case "${TARGET_OPTION}" in
    pages)
        LOCAL_PATHS=("user/pages/")
        REMOTE_TARGETS=("${DEPLOY_REMOTE_PATH%/}/user/pages/")
        ;;
    config)
        LOCAL_PATHS=("user/config/")
        REMOTE_TARGETS=("${DEPLOY_REMOTE_PATH%/}/user/config/")
        ;;
    both)
        LOCAL_PATHS=("user/pages/" "user/config/")
        REMOTE_TARGETS=("${DEPLOY_REMOTE_PATH%/}/user/pages/" "${DEPLOY_REMOTE_PATH%/}/user/config/")
        ;;
    user)
        LOCAL_PATHS=("user/")
        REMOTE_TARGETS=("${DEPLOY_REMOTE_PATH%/}/user/")
        ;;
    all)
        LOCAL_PATHS=("./")
        REMOTE_TARGETS=("${DEPLOY_REMOTE_PATH%/}/")
        ;;
    *)
        echo "❌ Error: Invalid target option '${TARGET_OPTION}'. Options: pages | config | both | user | all"
        exit 1
        ;;
esac

echo ""
echo "🚀 Starting Deployment Process..."
echo "Method:      ${DEPLOY_METHOD}"
echo "Target Path: ${DEPLOY_REMOTE_PATH}"
echo "Target Type: ${TARGET_OPTION}"
echo ""

cd "${PROJECT_ROOT}"

# Common exclusions list (Cache, logs, temporary files, git)
EXCLUDES=(
    --exclude=".git*"
    --exclude="cache/*"
    --exclude="logs/*"
    --exclude="*.log"
    --exclude="tmp/*"
    --exclude="backup/*"
    --exclude=".env.deploy"
)

# LOCAL DIRECTORY SYNC METHOD
if [ "${DEPLOY_METHOD}" = "local_sync" ]; then
    for idx in "${!LOCAL_PATHS[@]}"; do
        SRC="${LOCAL_PATHS[$idx]}"
        DEST="${REMOTE_TARGETS[$idx]}"

        mkdir -p "${DEST}"
        echo "📦 Syncing local [${SRC}] ===> local target [${DEST}]"
        rsync -rlptD --delete --no-t "${EXCLUDES[@]}" "${SRC}" "${DEST}"
    done

# RSYNC SSH DEPLOYMENT METHOD
elif [ "${DEPLOY_METHOD}" = "rsync" ]; then
    if [ -z "${DEPLOY_HOST}" ] || [ -z "${DEPLOY_USER}" ]; then
        echo "❌ Error: DEPLOY_HOST and DEPLOY_USER are required for rsync SSH deployment method."
        exit 1
    fi

    SSH_CMD="ssh -p ${DEPLOY_PORT:-22}"
    if [ -n "${DEPLOY_KEY_PATH}" ] && [ -f "${DEPLOY_KEY_PATH}" ]; then
        SSH_CMD="ssh -i ${DEPLOY_KEY_PATH} -p ${DEPLOY_PORT:-22}"
    fi

    RSYNC_OPTS=(-rlptD --delete --no-t -e "${SSH_CMD}")
    RSYNC_OPTS+=("${EXCLUDES[@]}")

    for idx in "${!LOCAL_PATHS[@]}"; do
        SRC="${LOCAL_PATHS[$idx]}"
        DEST="${DEPLOY_USER}@${DEPLOY_HOST}:${REMOTE_TARGETS[$idx]}"

        echo "📦 Syncing local [${SRC}] ===> remote [${DEST}]"
        rsync "${RSYNC_OPTS[@]}" "${SRC}" "${DEST}"
    done

# FTP DEPLOYMENT METHOD
elif [ "${DEPLOY_METHOD}" = "ftp" ]; then
    if command -v lftp >/dev/null 2>&1; then
        echo "📡 Using lftp for FTP deployment..."
        for idx in "${!LOCAL_PATHS[@]}"; do
            SRC="${LOCAL_PATHS[$idx]}"
            DEST="${REMOTE_TARGETS[$idx]}"

            echo "📦 Syncing local [${SRC}] ===> FTP remote [${DEST}]"
            lftp -u "${DEPLOY_USER},${DEPLOY_PASSWORD}" -p "${DEPLOY_PORT:-21}" "ftp://${DEPLOY_HOST}" <<EOF
set ftp:ssl-allow no
set net:timeout 10
set net:max-retries 2
mirror -R --delete --verbose --exclude-glob .git* --exclude-glob cache/ --exclude-glob logs/ --exclude-glob backup/ "${SRC}" "${DEST}"
quit
EOF
        done
    else
        echo "❌ Error: FTP deployment requires 'lftp' to be installed."
        exit 1
    fi
else
    echo "❌ Error: Unsupported DEPLOY_METHOD '${DEPLOY_METHOD}'. Options: local_sync, rsync, ftp"
    exit 1
fi

echo ""
echo "✅ Deployment completed successfully!"
