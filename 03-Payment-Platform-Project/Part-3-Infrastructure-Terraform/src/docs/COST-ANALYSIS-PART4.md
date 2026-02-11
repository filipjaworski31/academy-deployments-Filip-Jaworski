# Cost Analysis: Managed vs Self-Hosted PostgreSQL

## Current Deployment (Student Environment)

### Managed PostgreSQL (Part 3)
- Tier: B1ms (1 vCPU, 2GB RAM)
- Cost: $15/month
- Use case: Development/testing

### VM-Based PostgreSQL (Part 4)
- VM: Standard_D2s_v3 (2 vCPU, 8GB RAM)
- Storage: Standard SSD 32GB
- Cost: $73/month
- **Result: +$58/month increase** ❌

## Root Cause Analysis

**Issue:** Tier mismatch
- Part 3 used minimum tier (B1ms) due to quota constraints
- Part 4 required D-series due to B-series capacity restrictions
- D2s_v3 is over-provisioned for B1ms workload equivalent

## Break-Even Analysis

| Managed Tier | Monthly | VM Equivalent | Monthly | Savings |
|--------------|---------|---------------|---------|---------|
| B1ms | $15 | B1s + HDD | $11 | $4 ✅ |
| D2s_v3 | $140 | D2s_v3 VM | $85 | $55 ✅ |
| D4ds_v4 | $338 | D4s_v3 VM | $160 | $178 ✅ |

**Break-even point:** D2s tier and above

## Production Recommendation

For payment platform (production workload):
- Current managed: D4ds_v4 ($338/month)
- Migrate to: D4s_v3 VM ($160/month)  
- **Savings: $178/month (53%)**

## Student Environment Constraint

Azure Student limitations:
- 10 vCPU quota total
- B-series capacity restrictions in West Europe
- Cannot deploy production-equivalent infrastructure

**Solution:** Demonstrate principle with available resources, document production path.
