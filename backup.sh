#!/bin/bash

# Configuration
DATE=$(date +%Y_%m_%d_%H%M%S)
BACKUP_DIR="/home/codebind/backup-system/backups"
OFFSITE_DIR="/home/codebind/backup-system/offsite"
LOG_FILE="/home/codebind/backup-system/logs/backup.log"
SOURCES="/home/codebind/documents /home/codebind/configs"
BACKUP_FILE="backup_$DATE.tar.gz"
RETENTION_DAYS=7

# Logging function
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

# Start backup
log "===== Backup started ====="

# Create the backup
log "Compressing folders: $SOURCES"
tar -czf "$BACKUP_DIR/$BACKUP_FILE" $SOURCES 2>> "$LOG_FILE"

# Check if backup succeeded
if [ $? -eq 0 ]; then
    SIZE=$(du -sh "$BACKUP_DIR/$BACKUP_FILE" | cut -f1)
    log "Backup successful: $BACKUP_FILE (Size: $SIZE)"
else
    log "ERROR: Backup failed!"
    exit 1
fi

# Copy to offsite location
cp "$BACKUP_DIR/$BACKUP_FILE" "$OFFSITE_DIR/"
log "Copied to offsite: $OFFSITE_DIR/$BACKUP_FILE"

# Rotate old backups
log "Rotating backups older than $RETENTION_DAYS days"
find "$BACKUP_DIR" -name "backup_*.tar.gz" -mtime +$RETENTION_DAYS -delete
find "$OFFSITE_DIR" -name "backup_*.tar.gz" -mtime +$RETENTION_DAYS -delete
log "Rotation complete"

log "===== Backup finished ====="
