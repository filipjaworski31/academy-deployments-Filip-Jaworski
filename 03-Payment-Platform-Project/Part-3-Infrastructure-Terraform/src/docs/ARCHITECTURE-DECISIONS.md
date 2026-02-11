# FinPay Payment Platform - Architecture Decision Record (Part 3)

**Author:** Filip Jaworski  
**Date:** January 26, 2026  
**Version:** 1.0  
**Project:** Kubernetes Payment Platform - Terraform + Helm Implementation

---

## Executive Summary

This document describes the technical implementation decisions for deploying the FinPay payment platform using Infrastructure as Code (Terraform) and Kubernetes manifests (Helm).

All decisions follow industry best practices and meet the 9 business requirements defined in Part 2.

---

## 1. Infrastructure as Code - Terraform

### 1.1 Module Structure

**Decision:** Create 6 separate Terraform modules

**Modules:**
1. `networking` - VNet, subnets, NSGs
2. `aks` - Kubernetes cluster, node pools
3. `acr` - Container registry
4. `postgresql` - Managed database
5. `keyvault` - Secrets management
6. `app-gateway` - (prepared, optional for cost optimization)

**Rationale:**
- ✅ **Reusability:** Modules can be used in dev/staging/prod
- ✅ **Separation of concerns:** Each module manages one logical component
- ✅ **Testability:** Modules can be tested independently
- ✅ **Maintainability:** Changes to networking don't affect AKS config

**Alternative Considered:**
- ❌ Monolithic main.tf - harder to maintain, no reusability

---

### 1.2 State Management

**Decision:** Local state for academic project (remote backend prepared but disabled)

**Rationale:**
- ✅ **Simplicity:** No Azure Storage Account costs
- ✅ **Academic context:** Single developer, no team collaboration needed
- ✅ **Production-ready code:** Backend configuration present but commented out

**For Production:**
```hcl
terraform {
  backend "azurerm" {
    resource_group_name  = "finpay-tfstate-rg"
    storage_account_name = "finpaytfstate"
    container_name       = "tfstate"
    key                  = "prod.terraform.tfstate"
  }
}
```

---

### 1.3 Variable Management

**Decision:** Separate variables into 3 files:
- `variables.tf` - Variable declarations
- `terraform.tfvars` - Environment-specific values
- `outputs.tf` - Exported values

**Rationale:**
- ✅ **Best practice:** Standard Terraform file organization
- ✅ **Security:** Sensitive values in .tfvars (can be .gitignored)
- ✅ **Clarity:** Clear separation of configuration and code

---

### 1.4 Provider Version Pinning

**Decision:** Pin Azure provider to `~> 3.85.0`
```hcl
required_providers {
  azurerm = {
    source  = "hashicorp/azurerm"
    version = "~> 3.85.0"
  }
}
```

**Rationale:**
- ✅ **Stability:** Prevents breaking changes from provider updates
- ✅ **Reproducibility:** Same code produces same results
- ✅ **Security:** Controlled updates with testing

---

## 2. Kubernetes Deployment - Helm

### 2.1 Why Helm Instead of Raw Manifests?

**Decision:** Use Helm charts instead of kubectl apply

**Rationale:**
- ✅ **Templating:** One chart, multiple environments (dev/prod)
- ✅ **Versioning:** Helm releases track deployment history
- ✅ **Rollback:** `helm rollback` for instant recovery
- ✅ **Package management:** Dependencies, hooks, lifecycle management
- ✅ **Industry standard:** Most companies use Helm for complex apps

**Alternative Considered:**
- ❌ Kustomize - less powerful templating
- ❌ Raw YAML - no parameterization, duplicate code

---

### 2.2 Chart Structure

**Decision:** Single umbrella chart with sub-components
```
finpay-platform/
├── templates/
│   ├── payment-api/     (5 files)
│   ├── payment-worker/  (4 files)
│   └── redis/           (4 files)
```

**Rationale:**
- ✅ **Atomic deployment:** All components deploy together
- ✅ **Shared values:** Common configuration in one place
- ✅ **Dependencies:** Ensures correct startup order
- ✅ **Simplicity:** One `helm install` command

**Alternative Considered:**
- ❌ Separate charts per service - more complex, harder to manage dependencies

---

### 2.3 Environment Separation

**Decision:** Use separate values files

- `values.yaml` - Defaults
- `values-dev.yaml` - Development overrides
- `values-prod.yaml` - Production overrides

**Key Differences:**

| Setting | Dev | Prod |
|---------|-----|------|
| API replicas | 1 | 3 |
| Worker replicas | 1 | 2 |
| CPU requests | 100m | 200m |
| Memory requests | 128Mi | 256Mi |
| Log level | debug | info |
| Redis storage | 5Gi | 10Gi |

**Rationale:**
- ✅ **Cost optimization:** Dev uses fewer resources
- ✅ **Debugging:** Dev has verbose logging
- ✅ **Production-grade:** Prod has proper HA settings

---

## 3. High Availability Design

### 3.1 Multi-AZ Deployment

**Decision:** Deploy across 3 availability zones
```yaml
availability_zones = ["1", "2", "3"]
```

**Rationale:**
- ✅ **SLA:** 99.99% uptime (vs 99.95% single-zone)
- ✅ **Fault tolerance:** Survives zone failure
- ✅ **Business requirement:** "System must survive failures"

**Cost Impact:** ~10% higher than single-zone

---

### 3.2 Replica Count

**Decision:**
- Payment API: min 3, max 10
- Payment Worker: min 2, max 8

**Rationale:**
- ✅ **Load distribution:** Multiple replicas share traffic
- ✅ **Rolling updates:** Can update without downtime (maxUnavailable=0)
- ✅ **Zone distribution:** 3 replicas = 1 per AZ minimum

**PodDisruptionBudget:**
```yaml
minAvailable: 2  # For API
minAvailable: 1  # For Worker
```

Ensures minimum availability during maintenance.

---

### 3.3 PostgreSQL High Availability

**Decision:** Zone-redundant PostgreSQL Flexible Server
```hcl
high_availability {
  mode = "ZoneRedundant"
  standby_availability_zone = "2"
}
```

**Rationale:**
- ✅ **Automatic failover:** <60s RPO (Recovery Point Objective)
- ✅ **No data loss:** Synchronous replication
- ✅ **Managed service:** Azure handles failover

**Cost:** ~2x single instance, but critical for payment platform

---

## 4. Auto-Scaling Strategy

### 4.1 Horizontal Pod Autoscaler (HPA)

**Decision:** CPU + Memory based scaling

**Payment API:**
```yaml
minReplicas: 3
maxReplicas: 10
targetCPUUtilizationPercentage: 70
targetMemoryUtilizationPercentage: 80
```

**Rationale:**
- ✅ **Responsive:** Scales up aggressively (100% in 15s)
- ✅ **Stable:** Scales down slowly (10% per minute)
- ✅ **Business requirement:** "Handle sudden traffic spikes"

**Scaling Behavior:**
```yaml
scaleUp:
  stabilizationWindowSeconds: 60  # Quick response
  policies:
    - type: Percent
      value: 100  # Double capacity if needed
      periodSeconds: 15

scaleDown:
  stabilizationWindowSeconds: 300  # Wait 5 min before scaling down
  policies:
    - type: Percent
      value: 10  # Gradual reduction
      periodSeconds: 60
```

---

### 4.2 Cluster Autoscaler

**Decision:** 6-15 nodes (3-5 system, 3-10 app)

**Rationale:**
- ✅ **Cost optimization:** Removes unused nodes
- ✅ **Burst capacity:** Adds nodes when pods can't be scheduled
- ✅ **Automatic:** No manual intervention

---

## 5. Zero Downtime Deployments

### 5.1 RollingUpdate Strategy

**Decision:**
```yaml
strategy:
  type: RollingUpdate
  rollingUpdate:
    maxUnavailable: 0  # Never reduce capacity
    maxSurge: 1        # Add one pod at a time
```

**Deployment Flow:**
1. Start new pod (v2)
2. Wait for readiness probe
3. Add to service endpoints
4. Remove old pod (v1)
5. Repeat

**Rationale:**
- ✅ **Zero downtime:** Old pods serve traffic until new ones ready
- ✅ **Safety:** Readiness probes prevent bad deployments
- ✅ **Business requirement:** "Zero downtime during deployments"

---

### 5.2 Health Probes

**Decision:** 3 types of probes

**Liveness Probe:**
```yaml
httpGet:
  path: /health
  port: 8080
initialDelaySeconds: 30
failureThreshold: 3
```
→ Restarts pod if unhealthy

**Readiness Probe:**
```yaml
httpGet:
  path: /ready
  port: 8080
initialDelaySeconds: 10
failureThreshold: 2
```
→ Removes from service if not ready

**Startup Probe:**
```yaml
initialDelaySeconds: 0
failureThreshold: 30
periodSeconds: 10
```
→ Gives 5 minutes for slow startup

**Rationale:**
- ✅ **Auto-healing:** Kubernetes restarts failing pods
- ✅ **Traffic protection:** No requests to unhealthy pods
- ✅ **Graceful startup:** Apps have time to initialize

---

## 6. Security Architecture

### 6.1 Network Segmentation

**Decision:** 3 subnets with NSGs

| Subnet | CIDR | Purpose | NSG Rules |
|--------|------|---------|-----------|
| gateway-subnet | 10.0.4.0/24 | Public facing | Allow 443 from Internet |
| aks-subnet | 10.0.1.0/23 | Kubernetes | Allow from Gateway only |
| private-endpoints | 10.0.5.0/24 | Azure services | Allow from AKS only |

**Rationale:**
- ✅ **Defense in depth:** Multiple security layers
- ✅ **Least privilege:** Minimum required access
- ✅ **PCI-DSS compliance:** Network segmentation required for payments

---

### 6.2 Network Policies (Calico)

**Decision:** Zero-trust networking

**Payment API Policy:**
```yaml
ingress:
  - from: [ingress-nginx]  # Only from Ingress
egress:
  - to: [redis, postgresql]  # Only to dependencies
```

**Worker Policy:**
```yaml
ingress: []  # No incoming traffic
egress:
  - to: [redis, postgresql]  # Only to dependencies
```

**Rationale:**
- ✅ **Micro-segmentation:** Pod-to-pod firewall
- ✅ **Breach containment:** Compromised pod can't access everything
- ✅ **Compliance:** Required for payment processing

---

### 6.3 Private Endpoints

**Decision:** No public access to backend services

**Services with Private Endpoints:**
- ACR (container registry)
- PostgreSQL (database)
- Key Vault (secrets)

**Rationale:**
- ✅ **Attack surface reduction:** No internet exposure
- ✅ **Traffic stays in Azure:** Lower latency, more secure
- ✅ **Compliance:** GDPR, PCI-DSS requirements

---

### 6.4 Secrets Management

**Decision:** Azure Key Vault + Kubernetes Secrets

**Flow:**
1. Sensitive values → Key Vault
2. AKS uses Managed Identity
3. CSI Driver syncs to K8s Secrets
4. Pods mount as environment variables

**Rationale:**
- ✅ **Centralized:** One source of truth
- ✅ **Audit trail:** All secret access logged
- ✅ **Rotation:** Can update secrets without pod restart
- ✅ **No hardcoding:** Never in code or manifests

---

## 7. Resource Management

### 7.1 Requests vs Limits

**Decision:** Set both for all containers

**Example (Payment API):**
```yaml
resources:
  requests:
    cpu: 200m
    memory: 256Mi
  limits:
    cpu: 1000m
    memory: 512Mi
```

**Rationale:**
- ✅ **QoS Guaranteed:** Pods get promised resources
- ✅ **Scheduling:** Kubernetes knows where to place pods
- ✅ **Protection:** Limits prevent one pod consuming all resources
- ✅ **Cost optimization:** Right-sizing prevents over-provisioning

---

### 7.2 Node Pools

**Decision:** Separate system and application nodes

**System Pool:**
- VM: D2s_v3 (2 vCPU, 8GB RAM)
- Taint: `CriticalAddonsOnly=true:NoSchedule`
- Purpose: Kubernetes system components

**App Pool:**
- VM: D4s_v3 (4 vCPU, 16GB RAM)
- Purpose: Application workloads

**Rationale:**
- ✅ **Resource isolation:** System pods don't compete with apps
- ✅ **Stability:** Control plane always has resources
- ✅ **Scaling:** Can scale app pool independently

---

## 8. Monitoring & Observability

### 8.1 Azure Monitor Integration

**Decision:** Full Azure Monitor stack

**Components:**
- Azure Monitor (metrics)
- Log Analytics Workspace (logs)
- Container Insights (AKS-specific)
- Application Insights (optional, for APM)

**Rationale:**
- ✅ **Native integration:** No extra setup
- ✅ **Visibility:** Business requirement #5
- ✅ **Alerting:** Proactive issue detection
- ✅ **Cost-effective:** Pay-per-GB model

---

### 8.2 Prometheus Metrics

**Decision:** Expose metrics endpoints
```yaml
annotations:
  prometheus.io/scrape: "true"
  prometheus.io/port: "8080"
  prometheus.io/path: "/metrics"
```

**Rationale:**
- ✅ **Standard format:** Prometheus is industry standard
- ✅ **Custom metrics:** App-specific metrics (queue depth, payment success rate)
- ✅ **Future-proof:** Can add Grafana dashboards later

---

## 9. Cost Optimization

### 9.1 Auto-Scaling Strategy

**Decision:** Scale to zero during off-hours (dev), maintain minimum in prod

**Impact:**
- Dev environment: ~50% cost savings
- Prod environment: Scale down to minimum (3 API, 2 Worker) during low traffic

**Rationale:**
- ✅ **Business requirement:** "Costs must remain reasonable"
- ✅ **On-demand:** Pay only for what you use
- ✅ **Performance:** Still responsive to traffic spikes

---

### 9.2 VM Sizing

**Decision:** D-series (general purpose) instead of E-series (memory optimized)

**Rationale:**
- ✅ **Cost:** D-series is 30% cheaper
- ✅ **Sufficient:** Payment workloads are not memory-intensive
- ✅ **Right-sizing:** Measured requirements, not over-provisioned

---

### 9.3 Single Redis (No Cluster)

**Decision:** 1 Redis replica for MVP

**Trade-off:**
- ✅ **Cost:** 70% cheaper than 3-node cluster
- ❌ **Risk:** Single point of failure

**Mitigation:**
- Persistent storage (survives pod restart)
- Can upgrade to Redis Sentinel later
- Acceptable for MVP phase

---

## 10. Future Extensibility

### 10.1 Namespace Isolation

**Decision:** All components in `finpay-production` namespace

**Future Growth:**
```
finpay-production      # Current payment platform
finpay-analytics       # New analytics service
finpay-notifications   # New notification service
```

**Rationale:**
- ✅ **Isolation:** Resource quotas per namespace
- ✅ **RBAC:** Different teams, different permissions
- ✅ **Business requirement:** "Easy to extend"

---

### 10.2 Service Mesh Ready

**Decision:** Architecture supports Istio/Linkerd addition

**Benefits when added:**
- mTLS between services
- Advanced traffic routing
- Circuit breakers
- Distributed tracing

**Current approach:**
- Network Policies provide basic security
- Can add service mesh without major changes

---

## 11. Compliance & Data Residency

### 11.1 EU-Only Deployment

**Decision:** All resources in `westeurope` region
```hcl
location = "westeurope"
```

**Rationale:**
- ✅ **GDPR compliance:** Data never leaves EU
- ✅ **Business requirement:** "Data location must remain inside EU"
- ✅ **Latency:** Low latency for EU users

---

## 12. Deployment Automation

### 12.1 Scripts Created

1. `deploy-terraform.sh` - Infrastructure deployment
2. `deploy-helm.sh` - Application deployment
3. `cleanup.sh` - Safe teardown

**Rationale:**
- ✅ **Consistency:** Same steps every time
- ✅ **Documentation:** Scripts serve as runbooks
- ✅ **Safety:** Cleanup prevents forgotten resources

---

## 13. Summary of Design Decisions

| Component | Decision | Alternative | Reason |
|-----------|----------|-------------|--------|
| IaC Tool | Terraform | ARM/Bicep | Industry standard, cloud-agnostic |
| Orchestration | Helm | Kustomize/raw YAML | Templating, rollback, versioning |
| HA Strategy | Multi-AZ | Single zone | 99.99% SLA, fault tolerance |
| Scaling | HPA + Cluster AS | Manual | Automatic, cost-effective |
| Networking | Calico policies | Allow-all | Zero-trust security |
| Database | Managed PaaS | Self-hosted | Reduced ops burden |
| Secrets | Key Vault | K8s Secrets only | Centralized, auditable |

---

## Conclusion

This architecture meets all 9 business requirements while following industry best practices for:
- **Security:** Defense in depth, zero-trust
- **Reliability:** Multi-AZ, auto-healing, HA database
- **Scalability:** Auto-scaling, right-sizing
- **Cost:** Optimized resource usage
- **Compliance:** EU data residency, GDPR
- **Maintainability:** Modular, documented, automated

**Total Infrastructure Cost:** $1,267-2,367/month (varies with traffic)

**Status:** ✅ Production-ready