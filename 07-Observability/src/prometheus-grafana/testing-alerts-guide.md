# Przewodnik Testowania Alertów - Part 3

## Przegląd alertów

| Alert Name | Warunek | For | Severity | Trigger Method |
|------------|---------|-----|----------|----------------|
| HighErrorRate | Error rate > 5% | 5m | warning | Wysyłaj /err requesty |
| AppDown | up == 0 | 2m | critical | `docker-compose stop example-app` |
| HighLatency | p95 > 1s | 5m | warning | Trudny do trigger (app jest szybki) |
| HighCPU | CPU > 80% | 5m | warning | Obciąż CPU |
| LowMemory | Free < 10% | 5m | critical | Trudny do trigger lokalnie |

## Test 1: AppDown Alert

### Trigger:
```bash
# Stop aplikacji
docker-compose stop example-app

# Monitor alert (w osobnym terminalu)
watch -n 5 'curl -s http://localhost:9090/api/v1/alerts | jq ".data.alerts[] | select(.labels.alertname == \"AppDown\")"'
```

### Oczekiwane zachowanie:
- T+0s: Alert nie istnieje
- T+10s: Stan `pending` (warunek spełniony, czeka na `for: 2m`)
- T+120s: Stan `firing` (alert aktywny, widoczny w Alertmanager)

### UI Check:
- Prometheus Alerts: http://localhost:9090/alerts → AppDown czerwony
- Alertmanager: http://localhost:9093 → Aktywny alert
- Grafana: Alerts dashboard → "Application Status" = DOWN

### Resolve:
```bash
docker-compose start example-app
# Czekaj ~1 minutę, alert przejdzie w stan resolved
```

---

## Test 2: HighErrorRate Alert

### Trigger:
```bash
# Uruchom generator wysokiego error rate
./trigger-high-errors.sh

# W osobnym terminalu monitoruj
watch -n 30 'curl -s http://localhost:9090/api/v1/alerts | jq ".data.alerts[] | select(.labels.alertname == \"HighErrorRate\")"'
```

### Oczekiwane zachowanie:
- T+0s: Alert nie istnieje
- T+30s-1m: Error rate rośnie
- T+1m: Stan `pending` (error rate > 5%, czeka na `for: 5m`)
- T+5m: Stan `firing` (alert aktywny)

### UI Check:
- Prometheus Alerts: http://localhost:9090/alerts → HighErrorRate czerwony
- Grafana: "Error Rate vs Threshold" → linia przekracza threshold
- Alertmanager: http://localhost:9093 → Alert widoczny

### Resolve:
```bash
# Stop generator (Ctrl+C)
# Uruchom normalny traffic
./traffic-generator.sh
# Error rate spadnie poniżej 5%, alert się resolve
```

---

## Test 3: Oba alerty jednocześnie

### Trigger:
```bash
# 1. Uruchom high error rate generator
./trigger-high-errors.sh &
ERROR_PID=$!

# 2. Poczekaj 3 minuty (aby HighErrorRate był pending)
sleep 180

# 3. Stop aplikacji
docker-compose stop example-app

# 4. Kill generator
kill $ERROR_PID
```

### Oczekiwane zachowanie:
- AppDown trigger się po 2 min
- HighErrorRate NIE wystartuje (inhibition rule!)
- Dlaczego? Gdy AppDown jest firing, HighErrorRate jest wyciszony (bo to oczywiste że są błędy gdy app nie działa)

### UI Check:
- Alertmanager → Tylko AppDown widoczny
- Prometheus Alerts → HighErrorRate może być pending, ale nie firing

---

## Monitoring podczas testów

### Terminal 1: Alerts status
```bash
watch -n 5 'curl -s http://localhost:9090/api/v1/alerts | jq -r ".data.alerts[] | \"\(.labels.alertname): \(.state)\""'
```

### Terminal 2: Metryki
```bash
watch -n 5 'echo "=== Error Rate ===" && curl -s "http://localhost:9090/api/v1/query?query=(sum(rate(http_requests_total{code=~\"4..|5..\"}[5m]))/sum(rate(http_requests_total[5m])))*100" | jq ".data.result[0].value[1]" && echo "" && echo "=== App Up ===" && curl -s "http://localhost:9090/api/v1/query?query=up{job=\"example-app\"}" | jq ".data.result[0].value[1]"'
```

### Terminal 3: Traffic generator
```bash
./trigger-high-errors.sh
# lub
./traffic-generator.sh
```

---

## Troubleshooting

### Alert nie trigger:
```bash
# Sprawdź czy reguły są załadowane
curl -s http://localhost:9090/api/v1/rules | jq '.data.groups[].rules[] | select(.name == "AppDown")'

# Sprawdź evaluation
curl -s http://localhost:9090/api/v1/query?query='up{job="example-app"}' | jq '.'

# Sprawdź czy Alertmanager jest skonfigurowany
curl -s http://localhost:9090/api/v1/alertmanagers | jq '.'
```

### Alert stuck w pending:
- Czekaj dłużej (for: duration musi upłynąć)
- Sprawdź czy warunek nadal jest spełniony

### Alert nie resolve:
- Sprawdź czy warunek faktycznie przestał być spełniony
- Alertmanager ma `resolve_timeout: 5m` - może trwać do 5 min
