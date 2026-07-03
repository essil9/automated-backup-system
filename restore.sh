#!/bin/bash

# Configuration
BACKUP_DIR="/home/codebind/backup-system/backups"
LOG_FILE="/home/codebind/backup-system/logs/backup.log"

# Logging function
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

# Show available backups
echo "===== Available Backups ====="
ls -lh "$BACKUP_DIR"/*.tar.gz 2>/dev/null

if [ $? -ne 0 ]; then
    echo "No backups found in $BACKUP_DIR"
    exit 1
fi

# Ask user which backup to restore
echo ""
echo "Enter the backup filename to restore:"
read BACKUP_FILE

# Check if file exists
if [ ! -f "$BACKUP_DIR/$BACKUP_FILE" ]; then
    echo "ERROR: Backup file not found!"
    exit 1
fi

# Restore
log "===== Restore started: $BACKUP_FILE ====="
tar -xzf "$BACKUP_DIR/$BACKUP_FILE" -C /

if [ $? -eq 0 ]; then
    log "Restore successful: $BACKUP_FILE"
    echo "Files restored successfully!"
else
    log "ERROR: Restore failed!"
    exit 1
fi

log "===== Restore finished ====="
