#!/bin/bash
set -e

# Create backup directory
mkdir -p /var/backups/postgresql
chown postgres:postgres /var/backups/postgresql

# Create .pgpass file for postgres user
cat > /var/lib/postgresql/.pgpass << 'PGPASS'
localhost:5432:finpay_db:finpay_app:5v0BCh1VibklktlK2Dp0oTs6C
*:*:*:finpay_app:5v0BCh1VibklktlK2Dp0oTs6C
PGPASS

chmod 600 /var/lib/postgresql/.pgpass
chown postgres:postgres /var/lib/postgresql/.pgpass

# Create backup script with password
tee /usr/local/bin/db-backup.sh > /dev/null << 'INNEREOF'
#!/bin/bash
set -e

export PGPASSWORD="5v0BCh1VibklktlK2Dp0oTs6C"

TIMESTAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_DIR="/var/backups/postgresql"
DATABASE="finpay_db"
USER="finpay_app"
RETENTION_DAYS=7

mkdir -p $BACKUP_DIR

pg_dump -U $USER -h localhost -d $DATABASE -Fc > $BACKUP_DIR/finpay_${TIMESTAMP}.backup

if pg_restore --list $BACKUP_DIR/finpay_${TIMESTAMP}.backup > /dev/null 2>&1; then
    echo "$(date): Backup successful - finpay_${TIMESTAMP}.backup" >> /var/log/db-backup.log
    size=$(du -h $BACKUP_DIR/finpay_${TIMESTAMP}.backup | cut -f1)
    echo "$(date): Backup size: $size" >> /var/log/db-backup.log
else
    echo "$(date): Backup FAILED - finpay_${TIMESTAMP}.backup" >> /var/log/db-backup.log
    exit 1
fi

find $BACKUP_DIR -name "finpay_*.backup" -mtime +$RETENTION_DAYS -delete 2>/dev/null

current_count=$(ls -1 $BACKUP_DIR/finpay_*.backup 2>/dev/null | wc -l)
echo "$(date): Total backups: $current_count" >> /var/log/db-backup.log
INNEREOF

chmod +x /usr/local/bin/db-backup.sh
chown postgres:postgres /usr/local/bin/db-backup.sh

# Test backup
sudo -u postgres /usr/local/bin/db-backup.sh

# Setup cron
(crontab -u postgres -l 2>/dev/null; echo "0 2 * * * /usr/local/bin/db-backup.sh >> /var/log/db-backup.log 2>&1") | crontab -u postgres -

echo "=== Backup Results ==="
ls -lh /var/backups/postgresql/
echo ""
cat /var/log/db-backup.log
echo ""
echo "=== Cron Job ==="
crontab -u postgres -l
echo ""
echo "SUCCESS: Backup script installed and tested"
