#!/bin/bash

# Configuration
DATE=$(date +%Y_%m_%d_%H%M%S)
BACKUP_DIR="/home/codebind/backup-system/backups"
OFFSITE_DIR="/home/codebind/backup-system/offsite"
LOG_FILE="/home/codebind/backup-system/logs/backup.log"
SOURCES="/home/codebind/documents /home/codebind/configs"
BACKUP_FILE="backup_$DATE.tar.gz"
RETENTION_DAYS=7
WEB_SERVER="server01@192.168.10.50"
SSH_KEY="/home/codebind/.ssh/id_ed25519"

# Logging function
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

# Start backup
log "===== Backup started ====="

# Local backup
log "Compressing local folders: $SOURCES"
tar -czf "$BACKUP_DIR/$BACKUP_FILE" $SOURCES 2>> "$LOG_FILE"

if [ $? -eq 0 ]; then
    SIZE=$(du -sh "$BACKUP_DIR/$BACKUP_FILE" | cut -f1)
    log "Local backup successful: $BACKUP_FILE (Size: $SIZE)"
else
    log "ERROR: Local backup failed!"
    exit 1
fi

# Remote backup - Linux Web Server
log "Backing up Linux Web Server..."
WEB_BACKUP_FILE="webserver_backup_$DATE.tar.gz"
ssh -i "$SSH_KEY" "$WEB_SERVER" "tar -czf /tmp/$WEB_BACKUP_FILE /etc/nginx /var/www/html 2>/dev/null"
scp -i "$SSH_KEY" "$WEB_SERVER:/tmp/$WEB_BACKUP_FILE" "$BACKUP_DIR/"
ssh -i "$SSH_KEY" "$WEB_SERVER" "rm /tmp/$WEB_BACKUP_FILE"

if [ $? -eq 0 ]; then
    SIZE=$(du -sh "$BACKUP_DIR/$WEB_BACKUP_FILE" | cut -f1)
    log "Web server backup successful: $WEB_BACKUP_FILE (Size: $SIZE)"
else
    log "ERROR: Web server backup failed!"
fi

# Copy to offsite
cp "$BACKUP_DIR/$WEB_BACKUP_FILE" "$OFFSITE_DIR/"
log "Copied web server backup to offsite"

# Rotate old backups
log "Rotating backups older than $RETENTION_DAYS days"
find "$BACKUP_DIR" -name "*.tar.gz" -mtime +$RETENTION_DAYS -delete
find "$OFFSITE_DIR" -name "*.tar.gz" -mtime +$RETENTION_DAYS -delete
log "Rotation complete"

log "===== Backup finished ====="
