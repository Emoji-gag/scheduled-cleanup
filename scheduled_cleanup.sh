#!/bin/bash
#
# scheduled_cleanup.sh
#
# Deletes temporary files every time this script runs.
# Intended to be run manually or on a schedule (e.g. via cron).

set -euo pipefail

# ============ CONFIGURATION ============
# Directories to clean. Add as many as you need.
TEMP_DIRS=(
    "/tmp/myapp"
    "/var/tmp/myapp"
)

# File patterns considered "temporary" within those directories
TEMP_PATTERNS=("*.tmp" "*.temp" "*.bak" "*~")

# Optional: also delete files older than N days instead of all matches.
# Set to 0 to delete all matching files regardless of age.
MIN_AGE_DAYS=0
# ========================================

log() {
    echo "[$(date +"%Y-%m-%d %H:%M:%S")] $*"
}

log "=== Scheduled cleanup started ==="

TOTAL_DELETED=0

for dir in "${TEMP_DIRS[@]}"; do
    if [ ! -d "$dir" ]; then
        log "WARNING: '$dir' does not exist. Skipping."
        continue
    fi

    log "Cleaning '$dir'..."

    for pattern in "${TEMP_PATTERNS[@]}"; do
        if [ "$MIN_AGE_DAYS" -gt 0 ]; then
            COUNT=$(find "$dir" -type f -name "$pattern" -mtime +"$MIN_AGE_DAYS" -print -delete | wc -l)
        else
            COUNT=$(find "$dir" -type f -name "$pattern" -print -delete | wc -l)
        fi
        TOTAL_DELETED=$((TOTAL_DELETED + COUNT))
    done
done

log "Cleanup complete. Total files deleted: $TOTAL_DELETED"
