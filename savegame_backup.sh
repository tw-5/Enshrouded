#!/bin/bash

# Set variables
SOURCE="/home/atom/enshrouded/savegame"
DEST="/mnt/backupdrive/savegame"
DATE=$(date +"%Y-%m-%d_%H-%M-%S")
DAY_OF_WEEK=$(date +"%u")  # 1=Monday, 7=Sunday
DAY_OF_MONTH=$(date +"%d")  # 01-31

# Ensure the backup directories exist
mkdir -p "${DEST}/son"
mkdir -p "${DEST}/father"
mkdir -p "${DEST}/grandfather"

# Create Son (Daily) Backup
SON_BACKUP_DIR="${DEST}/son/backup_${DATE}"
mkdir -p "$SON_BACKUP_DIR"
rsync -av --delete "$SOURCE/" "$SON_BACKUP_DIR/"

# Create Father (Weekly) Backup (Only on Sundays)
if [ "$DAY_OF_WEEK" -eq 7 ]; then
    WEEKLY_BACKUP_DIR="${DEST}/father/backup_week_${DATE}"
    mkdir -p "$WEEKLY_BACKUP_DIR"
    rsync -av --delete "$SOURCE/" "$WEEKLY_BACKUP_DIR/"
fi

# Create Grandfather (Monthly) Backup (Only on the 1st of the month)
if [ "$DAY_OF_MONTH" -eq 01 ]; then
    MONTHLY_BACKUP_DIR="${DEST}/grandfather/backup_month_${DATE}"
    mkdir -p "$MONTHLY_BACKUP_DIR"
    rsync -av --delete "$SOURCE/" "$MONTHLY_BACKUP_DIR/"
fi

# Clean up: Retain only backups of the last 30 days for daily (Son)
find "${DEST}/son" -mindepth 1 -maxdepth 1 -type d -mtime +30 -exec rm -rf {} \;

# Clean up: Retain only backups of the last 12 weeks for weekly (Father)
find "${DEST}/father" -mindepth 1 -maxdepth 1 -type d -mtime +84 -exec rm -rf {} \;  # 12 weeks = 84 days

# Clean up: Retain only backups of the last 12 months for monthly (Grandfather)
find "${DEST}/grandfather" -mindepth 1 -maxdepth 1 -type d -mtime +365 -exec rm -rf {} \;  # 12 months = 365 days

