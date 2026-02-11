#!/bin/bash
set -e

PG_VERSION=$(ls /etc/postgresql/ | head -1)
PG_HBA="/etc/postgresql/${PG_VERSION}/main/pg_hba.conf"

# Backup original
cp $PG_HBA ${PG_HBA}.backup

# Add local MD5 authentication for finpay_app BEFORE peer authentication
sed -i '/^local.*all.*postgres.*peer/i local   all             finpay_app                              md5' $PG_HBA

# Restart PostgreSQL
systemctl restart postgresql

# Show updated config
echo "=== Updated pg_hba.conf ==="
grep -v "^#" $PG_HBA | grep -v "^$"

# Test connection
echo ""
echo "=== Testing Connection ==="
PGPASSWORD="5v0BCh1VibklktlK2Dp0oTs6C" psql -U finpay_app -d finpay_db -c "SELECT version();"

echo ""
echo "SUCCESS: Authentication fixed"
