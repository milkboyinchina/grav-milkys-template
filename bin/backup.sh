#!/usr/bin/env bash
# ==============================================================================
# Cross-Platform Local Backup Script (Bash / Posix Shell / Linux / macOS / WSL)
# Creates compressed tar.gz backups with site URL/domain and date prefix.
# Output destination: ./backup/
# ==============================================================================

set -e

# Resolve script directory and project root directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

ENV_FILE="${PROJECT_ROOT}/.env.deploy"

# Load environment configuration if available
if [ -f "${ENV_FILE}" ]; then
    export $(grep -v '^#' "${ENV_FILE}" | grep -v '^\s*$' | xargs)
fi

# Set defaults if not defined in .env.deploy
SITE_URL_OR_DOMAIN="${SITE_URL_OR_DOMAIN:-personal-cv-site}"
# Clean domain string for filename safety (remove http://, https://, slashes)
DOMAIN_PREFIX=$(echo "${SITE_URL_OR_DOMAIN}" | sed -e 's|^https*://||' -e 's|/||g' -e 's|[^a-zA-Z0-9.-]|-|g')

LOCAL_BACKUP_DIR="${LOCAL_BACKUP_DIR:-./backup}"

# Ensure relative backup directory path resolves under project root
if [[ "${LOCAL_BACKUP_DIR}" != /* ]]; then
    BACKUP_DEST_DIR="${PROJECT_ROOT}/${LOCAL_BACKUP_DIR#./}"
else
    BACKUP_DEST_DIR="${LOCAL_BACKUP_DIR}"
fi

# Ensure output backup directory exists
mkdir -p "${BACKUP_DEST_DIR}"

# Target selection (Accept CLI argument or prompt interactively)
TARGET_OPTION="${1:-}"

if [ -z "${TARGET_OPTION}" ]; then
    echo "======================================================================="
    echo "                 GRAV CMS LOCAL BACKUP UTILITY                         "
    echo "======================================================================="
    echo "Select component to back up into [${BACKUP_DEST_DIR}]:"
    echo "  1) pages       - Backup user/pages/"
    echo "  2) config      - Backup user/config/"
    echo "  3) both        - Backup user/pages/ AND user/config/"
    echo "  4) user        - Backup complete user/ directory"
    echo "  5) full        - Backup complete Grav project (excluding cache/vendor)"
    echo "  6) cancel      - Exit without backing up"
    echo "======================================================================="
    read -rp "Enter choice [1-6] (or name: pages|config|both|user|full): " USER_CHOICE

    case "${USER_CHOICE}" in
        1|pages) TARGET_OPTION="pages" ;;
        2|config) TARGET_OPTION="config" ;;
        3|both) TARGET_OPTION="both" ;;
        4|user) TARGET_OPTION="user" ;;
        5|full) TARGET_OPTION="full" ;;
        *) echo "Cancelled backup."; exit 0 ;;
    esac
fi

DATE_STAMP=$(date +"%Y-%m-%d_%H%M%S")
ARCHIVE_NAME="${DOMAIN_PREFIX}_${DATE_STAMP}_${TARGET_OPTION}.tar.gz"
ARCHIVE_PATH="${BACKUP_DEST_DIR}/${ARCHIVE_NAME}"

echo ""
echo "📦 Starting Local Backup Process..."
echo "Domain Prefix: ${DOMAIN_PREFIX}"
echo "Date Stamp:    ${DATE_STAMP}"
echo "Target Type:   ${TARGET_OPTION}"
echo "Output Path:   ${ARCHIVE_PATH}"
echo ""

cd "${PROJECT_ROOT}"

EXCLUDE_FLAGS=(
    --exclude="cache/*"
    --exclude="user/data/cache/*"
    --exclude="logs/*"
    --exclude="tmp/*"
    --exclude="backup/*"
    --exclude=".git*"
    --exclude="vendor/*"
)

case "${TARGET_OPTION}" in
    pages)
        tar czf "${ARCHIVE_PATH}" "${EXCLUDE_FLAGS[@]}" user/pages
        ;;
    config)
        tar czf "${ARCHIVE_PATH}" "${EXCLUDE_FLAGS[@]}" user/config
        ;;
    both)
        tar czf "${ARCHIVE_PATH}" "${EXCLUDE_FLAGS[@]}" user/pages user/config
        ;;
    user)
        tar czf "${ARCHIVE_PATH}" "${EXCLUDE_FLAGS[@]}" user
        ;;
    full)
        tar czf "${ARCHIVE_PATH}" "${EXCLUDE_FLAGS[@]}" .
        ;;
    *)
        echo "❌ Error: Invalid target option '${TARGET_OPTION}'. Options: pages | config | both | user | full"
        exit 1
        ;;
esac

ARCHIVE_SIZE=$(du -h "${ARCHIVE_PATH}" | cut -f1)

echo "======================================================================="
echo "✅ Backup successfully created!"
echo "📁 Archive File: ${ARCHIVE_PATH}"
echo "📊 Archive Size: ${ARCHIVE_SIZE}"
echo "======================================================================="
