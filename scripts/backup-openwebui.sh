#!/bin/bash
set -e
BACKUP_FILE="open-webui-backup-$(date +%F).tar.gz"
tar czf "$BACKUP_FILE" /opt/open-webui
echo "Backup created: $BACKUP_FILE"