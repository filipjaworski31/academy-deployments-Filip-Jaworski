# Prometheus & Grafana Observability Stack

Production-ready monitoring solution implementing full observability stack with Prometheus, Grafana, Alertmanager, and Blackbox Exporter.

## Architecture
```
+-----------------------------------------------------------------+
|                    Docker Compose Stack                         |
+-----------------------------------------------------------------+
|                                                                 |
|  +-------------+       +-------------+       +-------------+    |
|  | Prometheus  |------>|   Grafana   |       |Alertmanager |    |
|  |    :9090    |       |    :3000    |       |    :9093    |    |
|  +------+------+       +-------------+       +------+------+    |
|         |                                            |          |
|         | scrapes                           alerts   |          |
|         v                                            |          |
|  +-------------+  +-------------+  +-----------------v------+   |
|  |    Node     |  |  Example    |  |    Blackbox Exporter   |   |
|  |  Exporter   |  |     App     |  |        :9115           |   |
|  |    :9100    |  |    :8080    |  +------------------------+   |
|  +-------------+  +-------------+                               |
|                                                                 |
+-----------------------------------------------------------------+
```

## Features

- **Multi-layer monitoring**: Infrastructure (Node Exporter), Application (custom metrics), Network (Blackbox probes)
- **Comprehensive alerting**: Rule-based alerting with Alertmanager integration
- **Visual dashboards**: Pre-configured Grafana dashboards with automatic provisioning
- **Infrastructure as Code**: Full stack defined in code, version-controlled
- **Production practices**: Proper labeling, annotations, severity levels, inhibition rules

## Quick Start

### Prerequisites

- Docker Desktop for Windows
- PowerShell 5.1 or later
- 4GB RAM minimum
- Ports available: 3000, 8080, 9090, 9093, 9100, 9115

### Deployment
```powershell
# Clone or navigate to project directory
cd prometheus-grafana

# Start the stack
docker-compose up -d

# Verify all services are running
docker-compose ps

# View logs
docker-compose logs -f
```

### Access Points

| Service | URL | Credentials |
|---------|-----|-------------|
| Grafana | http://localhost:3000 | admin / 2026 |
| Prometheus | http://localhost:9090 | - |
| Alertmanager | http://localhost:9093 | - |
| Example App | http://localhost:8080 | - |

## Project Structure
```
prometheus-grafana/
 docker-compose.yml              # Service definitions
 prometheus-config/
    prometheus.yml              # Scrape configurations
    alerts.yml                  # Alert rule definitions
 alertmanager/
    alertmanager.yml            # Alert routing and receivers
 blackbox/
    blackbox.yml                # Probe module configurations
 grafana/
    provisioning/
        datasources/
           prometheus.yml      # Auto-configured datasource
        dashboards/
            dashboard.yml       # Dashboard provider
            node-exporter-full.json
            app-monitoring.json
            alerts-dashboard.json
 traffic-generator.sh            # Generates normal HTTP traffic
 traffic-generator-high-errors.sh # Generates high error rate
 promql-examples.md              # PromQL query reference
 testing-alerts-guide.md         # Alert testing procedures
 README.md
```

## Monitoring Components

### Scraped Targets

- **prometheus**: Self-monitoring (scrape_interval: 15s)
- **node-exporter**: System metrics - CPU, memory, disk, network (scrape_interval: 15s)
- **example-app**: Application metrics - request rate, errors, latency (scrape_interval: 5s)
- **blackbox-http-2xx**: HTTP probe for root endpoint (expect 200)
- **blackbox-http-4xx**: HTTP probe for error endpoint (expect 404)

### Alert Rules

| Alert Name | Condition | Duration | Severity | Description |
|------------|-----------|----------|----------|-------------|
| AppDown | up{job="example-app"} == 0 | 2m | critical | Application unreachable |
| HighErrorRate | error_rate > 5% | 5m | warning | Elevated HTTP error rate |
| HighLatency | p95 > 1s | 5m | warning | Request latency degradation |
| HighCPU | cpu_usage > 80% | 5m | warning | CPU saturation |
| LowMemory | free_memory < 10% | 5m | critical | Memory exhaustion risk |

### Dashboards

1. **Node Exporter Full** (Grafana ID: 1860)
   - System-level metrics: CPU, memory, disk I/O, network traffic
   - Host uptime and system load

2. **App Monitoring - Example App**
   - RED method implementation: Rate, Errors, Duration
   - Request rate by status code
   - Error rate percentage gauge
   - Latency percentiles (p50, p95, p99)
   - Application health status

3. **Alerts & Blackbox Monitoring**
   - Active firing alerts table
   - Error rate vs threshold visualization
   - Application availability gauge
   - Blackbox probe success metrics
   - HTTP probe duration trends

## Configuration

### Prometheus

Key configurations in `prometheus-config/prometheus.yml`:
```yaml
global:
  scrape_interval: 15s
  evaluation_interval: 15s

rule_files:
  - "alerts.yml"

alerting:
  alertmanagers:
    - static_configs:
        - targets: ['alertmanager:9093']
```

### Alertmanager

Alert routing configuration in `alertmanager/alertmanager.yml`:

- **Grouping**: Alerts grouped by alertname, cluster, service
- **Timing**: 10s group wait, 10s group interval, 3h repeat interval
- **Routing**: Severity-based routing (critical vs warning)
- **Inhibition**: AppDown suppresses HighErrorRate for same job

### Blackbox Exporter

Probe modules in `blackbox/blackbox.yml`:

- **http_2xx**: Validates 200 response codes
- **http_4xx**: Validates 404 response codes (for error endpoints)
- **tcp_connect**: TCP port availability checks
- **icmp**: ICMP ping checks

## Testing

### Alert Testing

#### Test AppDown Alert
```powershell
# Stop application
docker-compose stop example-app

# Wait for alert (2 minutes)
Start-Sleep -Seconds 130

# Verify alert state
$alerts = Invoke-RestMethod -Uri "http://localhost:9090/api/v1/alerts"
$alerts.data.alerts | Where-Object { $_.labels.alertname -eq "AppDown" }

# Restore service
docker-compose start example-app
```

#### Test HighErrorRate Alert
```powershell
# Generate high error rate traffic
.\traffic-generator-high-errors.sh

# Monitor alert state (fires after 5 minutes)
# Check: http://localhost:9090/alerts

# Restore normal traffic
.\traffic-generator.sh
```

### Traffic Generation
```powershell
# Normal traffic pattern (80% success, 20% errors)
.\traffic-generator.sh

# High error rate (100% errors)
.\traffic-generator-high-errors.sh
```

## Useful PromQL Queries
```promql
# System Metrics
100 - (avg(rate(node_cpu_seconds_total{mode="idle"}[5m])) * 100)           # CPU usage
100 - (node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes * 100)   # Memory usage
node_filesystem_avail_bytes{mountpoint="/"} / 1024^3                        # Available disk (GB)

# Application Metrics
rate(http_requests_total[5m])                                                # Request rate
sum(rate(http_requests_total{code=~"5.."}[5m])) / 
  sum(rate(http_requests_total[5m])) * 100                                  # Error rate %
histogram_quantile(0.95, 
  sum(rate(http_request_duration_seconds_bucket[5m])) by (le))              # P95 latency

# Blackbox Metrics
probe_success                                                                # Probe success (1=up, 0=down)
probe_http_duration_seconds                                                  # HTTP response time
```

## Maintenance

### Service Management
```powershell
# Stop all services
docker-compose down

# Stop and remove volumes (WARNING: deletes metric history)
docker-compose down -v

# Restart specific service
docker-compose restart prometheus

# View service logs
docker-compose logs -f grafana

# Scale services (if needed)
docker-compose up -d --scale example-app=3
```

### Configuration Validation
```powershell
# Validate Prometheus configuration
docker exec prometheus promtool check config /etc/prometheus/prometheus.yml

# Validate alert rules
docker exec prometheus promtool check rules /etc/prometheus/alerts.yml

# Test Alertmanager config
docker exec alertmanager amtool check-config /etc/alertmanager/alertmanager.yml
```

### Backup and Restore
```powershell
# Backup Prometheus data
docker run --rm -v prometheus-grafana_prometheus-data:/data -v ${PWD}:/backup alpine tar czf /backup/prometheus-backup.tar.gz /data

# Backup Grafana data
docker run --rm -v prometheus-grafana_grafana-data:/data -v ${PWD}:/backup alpine tar czf /backup/grafana-backup.tar.gz /data

# Restore (after docker-compose down -v)
docker run --rm -v prometheus-grafana_prometheus-data:/data -v ${PWD}:/backup alpine tar xzf /backup/prometheus-backup.tar.gz -C /
```

## Best Practices Implemented

### Infrastructure as Code
- All configurations version-controlled
- Declarative service definitions
- Reproducible deployments

### Observability
- Multi-layer monitoring (infrastructure, application, network)
- RED method for service metrics
- Outside-in perspective with Blackbox probes

### Alerting
- Alert on symptoms, not causes
- Appropriate severity levels
- Inhibition rules to reduce noise
- Actionable annotations with runbook links

### Operations
- Automatic dashboard provisioning
- Persistent storage for metrics
- Health checks for all services
- Clear separation of concerns

## Troubleshooting

### Services Not Starting
```powershell
# Check service status
docker-compose ps

# View detailed logs
docker-compose logs [service-name]

# Verify port availability
netstat -ano | findstr "9090"
```

### No Metrics Appearing
```powershell
# Verify target health
Invoke-RestMethod -Uri "http://localhost:9090/api/v1/targets"

# Check scrape configuration
docker exec prometheus cat /etc/prometheus/prometheus.yml

# Verify network connectivity
docker exec prometheus wget -O- http://node-exporter:9100/metrics
```

### Alerts Not Firing
```powershell
# Check rule evaluation
Invoke-RestMethod -Uri "http://localhost:9090/api/v1/rules"

# Verify Alertmanager connectivity
Invoke-RestMethod -Uri "http://localhost:9090/api/v1/alertmanagers"

# Check alert expression
Invoke-RestMethod -Uri "http://localhost:9090/api/v1/query?query=up{job='example-app'}"
```

## Performance Tuning

### Retention and Storage

Default retention: 15 days. Modify in `docker-compose.yml`:
```yaml
command:
  - '--storage.tsdb.retention.time=30d'  # Increase to 30 days
```

### Scrape Intervals

Balance between granularity and resource usage:
- Infrastructure metrics: 15-30s
- Application metrics: 5-15s
- Expensive queries: 60s+

### Resource Limits

Add resource constraints in `docker-compose.yml`:
```yaml
services:
  prometheus:
    deploy:
      resources:
        limits:
          cpus: '2'
          memory: 2G
```

## Security Considerations

### Production Recommendations

1. Change default Grafana password immediately
2. Enable HTTPS/TLS for all services
3. Implement authentication for Prometheus and Alertmanager
4. Use secrets management for sensitive credentials
5. Restrict network access with firewall rules
6. Enable audit logging
7. Regular security updates for container images

### Network Security
```yaml
# Example: Restrict external access
services:
  prometheus:
    ports:
      - "127.0.0.1:9090:9090"  # Bind to localhost only
```

## Extending the Stack

### Adding New Exporters

1. Add service definition to `docker-compose.yml`
2. Add scrape job to `prometheus-config/prometheus.yml`
3. Restart Prometheus: `docker-compose restart prometheus`

### Creating Custom Dashboards

1. Design dashboard in Grafana UI
2. Export JSON via Dashboard Settings
3. Place in `grafana/provisioning/dashboards/`
4. Restart Grafana: `docker-compose restart grafana`

### Adding Alert Receivers

Configure in `alertmanager/alertmanager.yml`:
```yaml
receivers:
  - name: 'slack-notifications'
    slack_configs:
      - api_url: 'https://hooks.slack.com/services/...'
        channel: '#alerts'
```

## References

- [Prometheus Documentation](https://prometheus.io/docs/)
- [Grafana Documentation](https://grafana.com/docs/)
- [Alertmanager Documentation](https://prometheus.io/docs/alerting/latest/alertmanager/)
- [Blackbox Exporter](https://github.com/prometheus/blackbox_exporter)
- [PromQL Basics](https://prometheus.io/docs/prometheus/latest/querying/basics/)
- [Node Exporter](https://github.com/prometheus/node_exporter)

## License

This project is provided as-is for educational and production use.

## Contributing

Contributions welcome. Please ensure:
- Configuration follows best practices
- Changes are tested locally
- Documentation is updated
- Commit messages are descriptive
