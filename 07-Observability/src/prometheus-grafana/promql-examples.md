# PromQL Queries - Przykłady dla Part 1

## Podstawowe queries

### Sprawdzenie czy targety są UP
```promql
up
```

### Sprawdzenie konkretnego job
```promql
up{job="prometheus"}
up{job="node-exporter"}
```

## CPU Metrics

### CPU usage per core (non-idle)
```promql
rate(node_cpu_seconds_total{mode!="idle"}[5m]) * 100
```

### Average CPU usage (all cores)
```promql
avg(rate(node_cpu_seconds_total{mode!="idle"}[5m])) * 100
```

### CPU usage by mode
```promql
rate(node_cpu_seconds_total[5m]) * 100
```

## Memory Metrics

### Total memory
```promql
node_memory_MemTotal_bytes / 1024 / 1024 / 1024
```

### Available memory GB
```promql
node_memory_MemAvailable_bytes / 1024 / 1024 / 1024
```

### Memory usage percentage
```promql
100 - (node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes * 100)
```

### Used memory GB
```promql
(node_memory_MemTotal_bytes - node_memory_MemAvailable_bytes) / 1024 / 1024 / 1024
```

## Disk Metrics

### Disk usage percentage (root)
```promql
100 - (node_filesystem_avail_bytes{mountpoint="/"} / node_filesystem_size_bytes{mountpoint="/"} * 100)
```

### Free disk space GB
```promql
node_filesystem_avail_bytes{mountpoint="/"} / 1024 / 1024 / 1024
```

### Total disk size GB
```promql
node_filesystem_size_bytes{mountpoint="/"} / 1024 / 1024 / 1024
```

## Network Metrics

### Network receive rate (bytes/sec)
```promql
rate(node_network_receive_bytes_total[5m])
```

### Network transmit rate (bytes/sec)
```promql
rate(node_network_transmit_bytes_total[5m])
```

### Network receive rate (MB/sec)
```promql
rate(node_network_receive_bytes_total[5m]) / 1024 / 1024
```

## System Metrics

### System load average (1m)
```promql
node_load1
```

### System uptime (days)
```promql
(time() - node_boot_time_seconds) / 86400
```

### Number of CPU cores
```promql
count(node_cpu_seconds_total{mode="idle"})
```

## Prometheus Internal Metrics

### Number of time series in Prometheus
```promql
prometheus_tsdb_head_series
```

### Prometheus scrape duration
```promql
prometheus_target_interval_length_seconds
```

### Prometheus rule evaluation duration
```promql
prometheus_rule_evaluation_duration_seconds
```

## Użyteczne funkcje

### rate() - per-second average increase
```promql
rate(node_cpu_seconds_total[5m])
```

### irate() - instant rate (last 2 points)
```promql
irate(node_cpu_seconds_total[5m])
```

### increase() - total increase over time range
```promql
increase(node_network_receive_bytes_total[1h])
```

### avg_over_time() - average over time window
```promql
avg_over_time(node_memory_MemAvailable_bytes[5m])
```

## Testowanie w Prometheus UI

1. Otwórz: http://localhost:9090
2. Wklej query w pole "Expression"
3. Kliknij "Execute"
4. Zobacz wyniki w tabeli lub na wykresie (zakładka "Graph")

## Testowanie przez API (z jq)
```bash
# Przykład: Query 'up'
curl -s 'http://localhost:9090/api/v1/query?query=up' | ./jq.exe '.data.result'

# Przykład: CPU usage
curl -s 'http://localhost:9090/api/v1/query?query=rate(node_cpu_seconds_total{mode!="idle"}[5m])*100' | ./jq.exe '.data.result'
```
