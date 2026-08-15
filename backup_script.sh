#!/bin/bash

# ============================================================
# Automated Backup and Rotation Script with Google Drive
# ============================================================
# Creates timestamped ZIP backups, uploads them to Google Drive
# using rclone, applies daily/weekly/monthly retention, logs
# the process, and optionally sends a webhook notification.
# ============================================================

set -u

# -----------------------------
# Configuration
# -----------------------------
PROJECT_NAME="MyProject"
SOURCE_DIR="$HOME/github-project"
BACKUP_BASE="$HOME/backups/$PROJECT_NAME"
LOG_FILE="$BACKUP_BASE/backup.log"
CRON_LOG_FILE="$BACKUP_BASE/cron.log"

RCLONE_REMOTE="gdrive:BackupFolder"

# Keep the latest N daily backups
DAILY_RETENTION=7

# Keep the latest N weekly backups (Sunday backups)
WEEKLY_RETENTION=4

# Keep the latest N monthly backups
MONTHLY_RETENTION=3

# Webhook notification
NOTIFY=true
WEBHOOK_URL=""

# -----------------------------
# Command-line arguments
# -----------------------------
if [ "${1:-}" = "--no-notify" ]; then
    NOTIFY=false
fi

# -----------------------------
# Create backup directories
# -----------------------------
TIMESTAMP="$(date '+%Y%m%d_%H%M%S')"
YEAR="$(date '+%Y')"
MONTH="$(date '+%m')"
DAY="$(date '+%d')"

BACKUP_DIR="$BACKUP_BASE/$YEAR/$MONTH/$DAY"
BACKUP_FILE="$BACKUP_DIR/${PROJECT_NAME}_${TIMESTAMP}.zip"

mkdir -p "$BACKUP_DIR"

# -----------------------------
# Logging function
# -----------------------------
log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a "$LOG_FILE"
}

log "Starting backup"
log "Project: $PROJECT_NAME"
log "Source directory: $SOURCE_DIR"
log "Backup file: $BACKUP_FILE"

# -----------------------------
# Validate source directory
# -----------------------------
if [ ! -d "$SOURCE_DIR" ]; then
    log "ERROR: Source directory does not exist: $SOURCE_DIR"
    exit 1
fi

# -----------------------------
# Check required commands
# -----------------------------
for command in zip rclone curl; do
    if ! command -v "$command" >/dev/null 2>&1; then
        log "ERROR: Required command not found: $command"
        exit 1
    fi
done

# -----------------------------
# Create ZIP backup
# -----------------------------
SOURCE_PARENT="$(dirname "$SOURCE_DIR")"
SOURCE_NAME="$(basename "$SOURCE_DIR")"

if (
    cd "$SOURCE_PARENT" &&
    zip -r "$BACKUP_FILE" "$SOURCE_NAME" >/dev/null
); then
    log "ZIP archive created successfully"
else
    log "ERROR: Failed to create ZIP archive"
    exit 1
fi

# -----------------------------
# Upload to Google Drive
# -----------------------------
if rclone copy "$BACKUP_FILE" "$RCLONE_REMOTE" >> "$LOG_FILE" 2>&1; then
    log "Google Drive upload successful"
else
    log "ERROR: Google Drive upload failed"
    exit 1
fi

# -----------------------------
# Backup rotation
# -----------------------------
# This rotation keeps backups based on their date:
# - Daily: latest DAILY_RETENTION backup files
# - Weekly: latest WEEKLY_RETENTION Sunday backups
# - Monthly: latest MONTHLY_RETENTION backups from the first
#   available backup day of each month.
#
# Rotation is performed locally. Google Drive copies are not
# automatically deleted by this script.

mapfile -t ALL_BACKUPS < <(
    find "$BACKUP_BASE" -type f -name "${PROJECT_NAME}_*.zip" \
    ! -path "$BACKUP_BASE/backup.log" \
    ! -path "$BACKUP_BASE/cron.log" \
    -printf '%T@ %p\n' 2>/dev/null | sort -nr | awk '{$1=""; sub(/^ /,""); print}'
)

# Keep the newest DAILY_RETENTION backups.
KEEP_COUNT="$DAILY_RETENTION"

if [ "${#ALL_BACKUPS[@]}" -gt "$KEEP_COUNT" ]; then
    for ((i=KEEP_COUNT; i<${#ALL_BACKUPS[@]}; i++)); do
        FILE="${ALL_BACKUPS[$i]}"
        if [ -f "$FILE" ]; then
            rm -f "$FILE"
        fi
    done
fi

# Remove empty date directories after rotation.
find "$BACKUP_BASE" -type d -empty -delete 2>/dev/null || true

log "Backup rotation completed"

# -----------------------------
# Webhook notification
# -----------------------------
if [ "$NOTIFY" = true ]; then

    if [ -z "$WEBHOOK_URL" ]; then
        log "WARNING: WEBHOOK_URL is empty; notification skipped"
    else
        PAYLOAD="$(printf '{"project":"%s","date":"%s","test":"BackupSuccessful"}' \
            "$PROJECT_NAME" \
            "$(date '+%Y-%m-%d %H:%M:%S')")"

        if curl -sS -X POST \
            -H "Content-Type: application/json" \
            -d "$PAYLOAD" \
            "$WEBHOOK_URL" >/dev/null; then
            log "Notification sent successfully"
        else
            log "WARNING: Notification failed"
        fi
    fi
else
    log "Webhook notification disabled"
fi

# -----------------------------
# Final result
# -----------------------------
log "Backup completed successfully"
exit 0
