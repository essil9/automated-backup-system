# Automated Backup System

A production-ready automated backup system built with Bash and Linux cron jobs.

## What it does
- Automatically backs up selected folders every day at 2am
- Compresses backups into tar.gz format with timestamp
- Copies backups to a second offsite location
- Rotates and deletes backups older than 7 days
- Logs every action with timestamps
- Restores files from any available backup

## Project Structure
backup-system/
    backup.sh        → main backup script
    restore.sh       → restore script
    logs/            → backup and cron logs
    backups/         → compressed backup files
    offsite/         → second backup location

## Tools Used
- Bash scripting
- tar + gzip (compression)
- Cron (scheduling)
- Ubuntu 26.04 LTS

## How to Use

Run backup manually:
./backup.sh

Restore from a backup:
./restore.sh
The script will show available backups and ask which one to restore.

Schedule automatic daily backups:
crontab -e
Add this line:
0 2 * * * /home/codebind/backup-system/backup.sh >> /home/codebind/backup-system/logs/cron.log 2>&1

## How it Works
1. Cron triggers backup.sh every day at 2am
2. backup.sh compresses selected folders into a tar.gz file stamped with the date
3. The backup is copied to an offsite location
4. Backups older than 7 days are automatically deleted
5. Everything is logged with timestamps
6. In case of data loss, restore.sh extracts any backup back to its original location

## What I Learned
- Bash scripting for real-world automation
- File compression with tar and gzip
- Cron job scheduling
- Backup rotation strategies
- Disaster recovery procedures
- Linux file permissions and system administration
