#!/bin/bash

# Create backup directory
mkdir -p /var/backups/postgresql
chown postgres:postgres /var/backups/postgresql

# Create backup script
cat > /usr/local/bin/db-backup.sh << 'SCRIPT'
#!/bin/bash
set -e

TIMESTAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_DIR="/var/backups/postgresql"
DATABASE="finpay_db"
USER="finpay_app"
RETENTION_DAYS=7

# Create backup directory
mkdir -p $BACKUP_DIR

# Dump database with compression
pg_dump -U $USER -Fc $DATABASE > $BACKUP_DIR/finpay_${TIMESTAMP}.backup

# Verify backup integrity
if pg_restore --list $BACKUP_DIR/finpay_${TIMESTAMP}.backup > /dev/null 2>&1; then
    echo "$(date): âœ… Backup successful - finpay_${TIMESTAMP}.backup" >> /var/log/db-backup.log
    size=$(du -h $BACKUP_DIR/finpay_${TIMESTAMP}.backup | cut -f1)
    echo "$(date): í³¦ Backup size: $size" >> /var/log/db-backup.log
else
    echo "$(date): âŒ Backup FAILED - finpay_${TIMESTAMP}.backup" >> /var/log/db-backup.log
    exit 1
fi

# Cleanup old backups
deleted_count=$(find $BACKUP_DIR -name "finpay_*.backup" -mtime +$RETENTION_DAYS 2>/dev/null | wc -l)
find $BACKUP_DIR -name "finpay_*.backup" -mtime +$RETENTION_DAYS -delete

if [ $deleted_count -gt 0 ]; then
    echo "$(date): í·‘ï¸  Deleted $deleted_count old backup(s)" >> /var/log/db-backup.log
fi

current_count=$(ls -1 $BACKUP_DIR/finpay_*.backup 2>/dev/null | wc -l)
echo "$(date): í³Š Total backups: $current_count" >> /var/log/db-backup.log
SCRIPT

# Set permissions
chmod +x /usr/local/bin/db-backup.sh
chown postgres:postgres /usr/local/bin/db-backup.sh

# Test backup
sudo -u postgres /usr/local/bin/db-backup.sh

# Show results
echo "=== Backup Test Result ==="
ls -lh /var/backups/postgresql/
cat /var/log/db-backup.log

# Setup cron
echo "0 2 * * * /usr/local/bin/db-backup.sh >> /var/log/db-backup.log 2>&1" | crontab -u postgres -

# Verify cron
echo "=== Cron Job ==="
crontab -u postgres -l

echo "âœ… Backup script created and tested successfully!"
