# Kubernetes Payment Platform - Part 4: Database Migration Summary

## Project Overview
Migration of PostgreSQL database from Azure Database for PostgreSQL Flexible Server (managed) to a self-managed PostgreSQL instance running on Azure Virtual Machine.

**Student:** Filip Jaworski  
**Date:** January 30, 2026  
**Environment:** Production (Azure West Europe)

---

## Infrastructure Deployed

### Virtual Machine
- **Name:** vm-postgres-prod
- **SKU:** Standard_D2s_v3 (2 vCPU, 8GB RAM)
- **OS:** Ubuntu 22.04 LTS
- **Location:** Private subnet (10.0.3.0/24)
- **Private IP:** 10.0.3.4
- **Data Disk:** 32GB Standard SSD

### PostgreSQL Configuration
- **Version:** PostgreSQL 14.20
- **Database:** finpay_db
- **User:** finpay_app
- **Listen Address:** * (all interfaces)
- **Max Connections:** 50
- **Shared Buffers:** 2GB

### Network Security
- **NSG Rules:**
  - Inbound: Port 5432 from AKS subnet (10.0.0.0/23)
  - Inbound: Port 22 from anywhere (SSH)
  - Outbound: Port 443 for package updates

### Backup System
- **Script:** /usr/local/bin/db-backup.sh
- **Location:** /var/backups/postgresql/
- **Schedule:** Daily at 02:00 UTC (cron)
- **Retention:** 7 days
- **Format:** Custom compressed (pg_dump -Fc)
- **Logging:** /var/log/db-backup.log

---

## Connection Details

### Connection String
```
postgresql://finpay_app:5v0BCh1VibklktlK2Dp0oTs6C@10.0.3.4:5432/finpay_db
```

### SSH Access
```bash
ssh azureuser@10.0.3.4
# (Use private key: ~/.ssh/finpay_vm_rsa)
```

### From Kubernetes Pods
```yaml
env:
  - name: DATABASE_URL
    value: "postgresql://finpay_app:PASSWORD@10.0.3.4:5432/finpay_db"
```

---

## Backup Verification

### Manual Backup Test
```bash
sudo -u postgres /usr/local/bin/db-backup.sh
```

### Check Backups
```bash
ls -lh /var/backups/postgresql/
cat /var/log/db-backup.log
```

### Restore Test
```bash
pg_restore --list /var/backups/postgresql/finpay_YYYYMMDD_HHMMSS.backup
```

---

## Cost Analysis

### Before Migration (Managed PostgreSQL)
- PostgreSQL Flexible Server B1ms: $15/month
- **Total:** $15/month

### After Migration (VM-based)
- VM Standard_D2s_v3: ~$70/month
- Managed Disk Standard SSD 32GB: $3/month
- **Total:** $73/month

### Cost Impact
- **Increase:** +$58/month (+387%)
- **Note:** Migration makes economic sense only for larger database tiers (D4ds: $338 → VM $140 = $198 savings)

### Recommendation
For production deployment with higher-tier managed PostgreSQL (D4ds_v4 or higher), VM migration provides significant cost savings. For B1ms tier, managed service is more cost-effective.

---

## Technical Decisions

### Why Standard_D2s_v3?
- Standard_B1ms and Standard_B2s had capacity restrictions in West Europe
- D2s_v3 provides reliable availability and better performance
- Suitable for development/testing workloads

### Why PostgreSQL 14 vs 15?
- PostgreSQL 15 not available in default Ubuntu 22.04 repositories
- Would require adding PostgreSQL APT repository
- PostgreSQL 14 is LTS and sufficient for this use case

### Authentication Method
- Local connections: peer authentication (postgres user)
- Remote connections: MD5 authentication (finpay_app user)
- Password stored in Key Vault: kv-finpay-prod-59k321

---

## Challenges Encountered

### 1. VM SKU Availability
**Issue:** Standard_B1ms and Standard_B2s not available in West Europe  
**Solution:** Switched to Standard_D2s_v3 (more widely available)  
**Impact:** Higher cost but reliable deployment

### 2. Cloud-Init PostgreSQL Installation Failed
**Issue:** Package postgresql-15 not found in repositories  
**Solution:** Used Azure Run Command to manually install PostgreSQL 14  
**Lesson:** Test cloud-init scripts in sandbox before production

### 3. Key Vault RBAC Permissions
**Issue:** Terraform couldn't create secrets (403 Forbidden)  
**Solution:** Added explicit RBAC role assignment for current user  
**Code:** azurerm_role_assignment.keyvault_secrets_officer

### 4. PostgreSQL Peer Authentication
**Issue:** pg_dump failed with "Peer authentication failed"  
**Solution:** Updated pg_hba.conf to use MD5 for finpay_app user  
**Fix:** Added local MD5 rule before peer authentication rules

---

## Next Steps (Not Implemented - Part 4 Scope)

### 1. Data Migration from Old Database
If migrating from existing managed PostgreSQL:
```bash
# On old database
pg_dump -h old-server.postgres.database.azure.com \
  -U admin -Fc finpay_db > migration.backup

# Copy to VM
scp migration.backup azureuser@10.0.3.4:/tmp/

# On VM
sudo -u postgres pg_restore -d finpay_db /tmp/migration.backup
```

### 2. Update Kubernetes Application
```bash
# Update secret with new connection string
kubectl create secret generic payment-api-secret \
  --from-literal=DATABASE_URL="postgresql://finpay_app:PASSWORD@10.0.3.4:5432/finpay_db" \
  -n finpay --dry-run=client -o yaml | kubectl apply -f -

# Rolling restart
kubectl rollout restart deployment/payment-api -n finpay
kubectl rollout restart deployment/payment-worker -n finpay
```

### 3. Decommission Old Database
```bash
# After 72h monitoring period
terraform destroy -target=module.postgresql
```

### 4. Production Enhancements
- [ ] Setup PostgreSQL replication (primary + standby)
- [ ] Upload backups to Azure Blob Storage
- [ ] Configure monitoring alerts
- [ ] Implement PITR (Point-in-Time Recovery)
- [ ] Setup automated failover

---

## Commands Reference

### Terraform
```bash
cd ~/Desktop/Cloud\ Academy/finpay-infrastructure/terraform/environments/prod

# Deploy infrastructure
terraform init
terraform plan -out=tfplan
terraform apply tfplan

# Get outputs
terraform output vm_database_private_ip
terraform output -raw vm_database_connection_string
```

### Azure CLI
```bash
# Execute commands on VM
az vm run-command invoke \
  --resource-group rg-finpay-prod \
  --name vm-postgres-prod \
  --command-id RunShellScript \
  --scripts "systemctl status postgresql"

# Serial console access
az serial-console connect \
  --resource-group rg-finpay-prod \
  --name vm-postgres-prod
```

### PostgreSQL Management
```bash
# Connect to database
export PGPASSWORD="5v0BCh1VibklktlK2Dp0oTs6C"
psql -U finpay_app -h 10.0.3.4 -d finpay_db

# Check databases
sudo -u postgres psql -c "\l"

# Check users
sudo -u postgres psql -c "\du"

# View configuration
cat /etc/postgresql/14/main/postgresql.conf
cat /etc/postgresql/14/main/pg_hba.conf
```

---

## Files Created

### Terraform Modules
- `terraform/modules/vm-database/main.tf`
- `terraform/modules/vm-database/variables.tf`
- `terraform/modules/vm-database/outputs.tf`
- `terraform/modules/vm-database/cloud-init.yaml`

### Scripts
- `scripts/setup-postgres-vm.sh`
- `scripts/fix-postgres-auth.sh`
- `scripts/install-backup-final.sh`

### Documentation
- `docs/PART4-MIGRATION-SUMMARY.md`

---

## Success Criteria ✅

- [x] VM infrastructure deployed via Terraform
- [x] PostgreSQL 14 installed and configured
- [x] Database and user created (finpay_db, finpay_app)
- [x] Network connectivity configured (port 5432 from AKS)
- [x] Automatic backups implemented (daily at 02:00)
- [x] Backup retention configured (7 days)
- [x] Connection string available in Key Vault
- [x] Documentation complete

---

## Lessons Learned

1. **Always check SKU availability** before designing infrastructure
2. **Test cloud-init scripts** in sandbox environments first
3. **RBAC permissions** require explicit role assignments in Terraform
4. **PostgreSQL authentication** methods must match connection patterns
5. **Cost analysis** is critical - VM migration isn't always cheaper
6. **Hybrid approaches** (Terraform + Azure CLI) are valid when needed

---

## Time Investment

- Infrastructure design: 2h
- Terraform module development: 3h
- Troubleshooting (SKU, cloud-init, RBAC): 4h
- PostgreSQL manual configuration: 2h
- Backup script development: 1h
- Testing and validation: 1h
- Documentation: 1h
- **Total:** ~14 hours

---

## Resources

- [PostgreSQL 14 Documentation](https://www.postgresql.org/docs/14/)
- [Azure VM Sizes](https://learn.microsoft.com/en-us/azure/virtual-machines/sizes)
- [Terraform AzureRM Provider](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)
