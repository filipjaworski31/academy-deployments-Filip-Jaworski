#!/bin/bash
set -e

echo "=== Installing PostgreSQL 14 ==="
apt-get update
apt-get install -y postgresql postgresql-contrib

echo "=== Starting PostgreSQL ==="
systemctl start postgresql
systemctl enable postgresql

echo "=== Configuring PostgreSQL ==="
POSTGRES_PASSWORD="5v0BCh1VibklktlK2Dp0oTs6C"

# Configure database
sudo -u postgres psql << EOSQL
ALTER USER postgres PASSWORD '$POSTGRES_PASSWORD';
CREATE USER finpay_app WITH PASSWORD '$POSTGRES_PASSWORD';
CREATE DATABASE finpay_db OWNER finpay_app;
GRANT ALL PRIVILEGES ON DATABASE finpay_db TO finpay_app;
EOSQL

# Find PostgreSQL version directory
PG_VERSION=$(ls /etc/postgresql/ | head -1)
PG_CONF_DIR="/etc/postgresql/${PG_VERSION}/main"

# Update postgresql.conf
sed -i "s/#listen_addresses = 'localhost'/listen_addresses = '*'/" ${PG_CONF_DIR}/postgresql.conf
sed -i "s/max_connections = 100/max_connections = 50/" ${PG_CONF_DIR}/postgresql.conf
sed -i "s/shared_buffers = 128MB/shared_buffers = 2GB/" ${PG_CONF_DIR}/postgresql.conf

# Update pg_hba.conf
echo "host    all             all             10.0.0.0/23             md5" >> ${PG_CONF_DIR}/pg_hba.conf

# Restart PostgreSQL
systemctl restart postgresql

echo "=== PostgreSQL Setup Complete ==="
systemctl status postgresql --no-pager
sudo -u postgres psql -c "\l"
sudo -u postgres psql -c "\du"

echo "PostgreSQL setup completed successfully" > /var/log/postgres-setup-complete.log
