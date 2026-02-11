# Kubernetes Helm Deployment
**Autor:** Filip Jaworski  
**Data:** 31.12.2025  
**Projekt:** nginx-app Helm Chart

---

## 📦 1. Przygotowanie środowiska

### Uruchomienie Minikube
```bash
# Start klastra Kubernetes
minikube start --driver=docker

# Sprawdzenie statusu
minikube status
kubectl get nodes
```

---

## 🔍 2. Walidacja Helm Chart

### Sprawdzenie struktury projektu
```bash
cd ~/Desktop/Cloud\ Academy/k8s-nginx-helm
ls -R nginx-app/
```

**Struktura:**
```
nginx-app/
├── Chart.yaml              # Metadata chart'u
├── values.yaml             # Parametry konfiguracyjne
├── charts/                 # Dependencies (pusty)
└── templates/              # Kubernetes templates
    ├── _helpers.tpl        # Helper functions
    ├── NOTES.txt           # Post-install notes
    ├── configmap.yaml      # ConfigMap template
    ├── deployment.yaml     # Deployment template
    ├── pvc.yaml           # PersistentVolumeClaim template
    ├── secret.yaml        # Secret template
    └── service.yaml       # Service template
```

### Lint (walidacja składni)
```bash
helm lint nginx-app/
```
**Oczekiwany output:** `1 chart(s) linted, 0 chart(s) failed`

### Template (generowanie manifestów)
```bash
helm template nginx-app ./nginx-app --namespace nginx-app
```
**Co robi:** Generuje finalne manifesty Kubernetes z wartości z `values.yaml` (bez instalacji)

### Dry-run (symulacja instalacji)
```bash
helm install nginx-app ./nginx-app --namespace nginx-app --create-namespace --dry-run --debug
```
**Co robi:** Testuje instalację bez faktycznego wdrożenia do klastra

---

## 🚀 3. Instalacja z lokalnego chart'u

### Instalacja
```bash
helm install nginx-app ./nginx-app --namespace nginx-app --create-namespace
```

**Parametry:**
- `nginx-app` - nazwa release
- `./nginx-app` - ścieżka do chart'u
- `--namespace nginx-app` - namespace docelowy
- `--create-namespace` - automatyczne utworzenie namespace

### Sprawdzenie statusu
```bash
# Status Helm release
helm list -n nginx-app

# Wszystkie zasoby Kubernetes
kubectl get all,pvc,configmap,secret -n nginx-app

# Szczegóły deployment
kubectl describe deployment nginx-app -n nginx-app

# Logi z aplikacji
kubectl logs -f deployment/nginx-app -n nginx-app
```

---

## 📦 4. Pakowanie i publikacja chart'u

### Pakowanie
```bash
helm package nginx-app/
```
**Output:** `nginx-app-0.1.1.tgz`

### Tworzenie Helm repository (GitHub Pages)
```bash
# Utwórz folder dla repo
mkdir helm-charts
mv nginx-app-0.1.1.tgz helm-charts/
cd helm-charts/

# Wygeneruj index.yaml
helm repo index . --url https://fiilipjaworski31.github.io/helm-charts

# Inicjalizacja Git i push do GitHub
git init
git add .
git commit -m "Initial Helm chart repository"
git remote add origin https://github.com/fiilipjaworski31/helm-charts.git
git push -u origin master
```

### Konfiguracja GitHub Pages
1. Wejdź do Settings → Pages
2. Source: `Deploy from a branch`
3. Branch: `master` / `/ (root)`
4. Save

Poczekaj 2-3 minuty na deployment.

---

## 🌐 5. Instalacja z remote repository

### Dodanie Helm repository
```bash
helm repo add filip-charts https://fiilipjaworski31.github.io/helm-charts
```

### Aktualizacja listy chart'ów
```bash
helm repo update
```

### Wyszukiwanie chart'u
```bash
helm search repo nginx-app
```

### Instalacja z remote repo
```bash
# Usuń poprzednią instalację (jeśli istnieje)
kubectl delete namespace nginx-app

# Zainstaluj z remote
helm install nginx-app-remote filip-charts/nginx-app \
  --namespace nginx-app \
  --create-namespace \
  --version 0.1.1
```

### Weryfikacja
```bash
# Status instalacji
helm list -n nginx-app

# Zasoby Kubernetes
kubectl get all -n nginx-app

# Sprawdzenie podów
kubectl get pods -n nginx-app -w
```

---

## 🌐 6. Testowanie aplikacji

### Utworzenie pliku index.html
```bash
kubectl exec -it deployment/nginx-app -n nginx-app -- sh -c \
  "cat > /usr/share/nginx/html/index.html << 'EOL'
<!DOCTYPE html>
<html>
<head><title>Helm Chart Success</title></head>
<body>
  <h1>Helm Chart Deployment Success</h1>
  <p>Chart Version: 0.1.1</p>
  <p>Deployed by: Filip Jaworski</p>
</body>
</html>
EOL"
```

### Dostęp do aplikacji

**Opcja 1: Minikube service (otwiera przeglądarkę)**
```bash
minikube service nginx-app -n nginx-app
```

**Opcja 2: Port-forward**
```bash
kubectl port-forward service/nginx-app -n nginx-app 8080:80
# Otwórz: http://localhost:8080
```

**Opcja 3: Sprawdzenie External IP**
```bash
kubectl get svc nginx-app -n nginx-app
```

---

## 🔧 7. Zarządzanie Helm release

### Upgrade (aktualizacja z nowymi wartościami)
```bash
helm upgrade nginx-app ./nginx-app \
  --namespace nginx-app \
  --set replicaCount=3 \
  --set image.tag=1.25-alpine
```

### Rollback (powrót do poprzedniej wersji)
```bash
# Historia zmian
helm history nginx-app -n nginx-app

# Rollback do revision 1
helm rollback nginx-app 1 -n nginx-app
```

### Uninstall (usunięcie release)
```bash
helm uninstall nginx-app -n nginx-app
```

### Usunięcie namespace
```bash
kubectl delete namespace nginx-app
```

---

## 📊 8. Przydatne komendy diagnostyczne

### Sprawdzenie wartości w chart'cie
```bash
helm show values nginx-app/
```

### Sprawdzenie wszystkich wartości użytych w instalacji
```bash
helm get values nginx-app -n nginx-app
```

### Manifest ostatniej instalacji
```bash
helm get manifest nginx-app -n nginx-app
```

### Sprawdzenie eventów w namespace
```bash
kubectl get events -n nginx-app --sort-by='.lastTimestamp'
```

### Debug problemów z podem
```bash
# Szczegóły poda
kubectl describe pod <POD_NAME> -n nginx-app

# Logi z kontenera
kubectl logs <POD_NAME> -n nginx-app

# Shell w kontenerze
kubectl exec -it <POD_NAME> -n nginx-app -- sh
```

---

## 🗂️ 9. Parametryzacja (values.yaml)

### Najważniejsze parametry

| Parametr | Domyślna wartość | Opis |
|----------|-----------------|------|
| `replicaCount` | `2` | Liczba replik deployment |
| `image.repository` | `nginx` | Obraz Docker |
| `image.tag` | `1.25-alpine` | Tag obrazu |
| `service.type` | `LoadBalancer` | Typ serwisu K8s |
| `service.port` | `80` | Port serwisu |
| `resources.requests.cpu` | `100m` | CPU request |
| `resources.requests.memory` | `64Mi` | Memory request |
| `resources.limits.cpu` | `200m` | CPU limit |
| `resources.limits.memory` | `128Mi` | Memory limit |
| `persistence.enabled` | `true` | Włączenie PVC |
| `persistence.size` | `1Gi` | Rozmiar wolumenu |

### Instalacja z custom values
```bash
helm install nginx-app ./nginx-app \
  --namespace nginx-app \
  --create-namespace \
  --set replicaCount=3 \
  --set service.type=ClusterIP \
  --set persistence.size=2Gi
```

Lub z pliku:
```bash
helm install nginx-app ./nginx-app \
  --namespace nginx-app \
  --create-namespace \
  -f custom-values.yaml
```

---

## 🛠️ 10. Troubleshooting

### Problem: Pod w stanie Pending
```bash
kubectl describe pod <POD_NAME> -n nginx-app
# Sprawdź Events - często brak zasobów lub problemy z PVC
```

### Problem: Pod w stanie CrashLoopBackOff
```bash
kubectl logs <POD_NAME> -n nginx-app
# Sprawdź logi kontenera
```

### Problem: Brak dostępu do aplikacji
```bash
# Sprawdź Service
kubectl get svc -n nginx-app

# Sprawdź endpoints
kubectl get endpoints -n nginx-app

# Sprawdź czy pod odpowiada
kubectl exec -it <POD_NAME> -n nginx-app -- curl localhost:80
```

### Problem: Helm pokazuje status "failed"
```bash
# Sprawdź szczegóły release
helm status nginx-app -n nginx-app

# Usuń failed release
helm uninstall nginx-app -n nginx-app

# Zainstaluj ponownie
helm install nginx-app ./nginx-app --namespace nginx-app --create-namespace
```

---

## 📚 Dodatkowe zasoby

- **Helm Documentation:** https://helm.sh/docs/
- **Kubernetes Documentation:** https://kubernetes.io/docs/
- **Chart Repository:** https://github.com/fiilipjaworski31/helm-charts
- **GitHub Pages Repo:** https://fiilipjaworski31.github.io/helm-charts

---

## ✅ Checklist weryfikacji

- [ ] Minikube uruchomiony i działający
- [ ] Helm chart poprawnie zwalidowany (lint passed)
- [ ] Chart zainstalowany lokalnie (status: deployed)
- [ ] Wszystkie pody w stanie Running
- [ ] Service ma przydzielony port/IP
- [ ] Aplikacja odpowiada na HTTP requests
- [ ] Chart spakowany (.tgz)
- [ ] Chart opublikowany na GitHub Pages
- [ ] Możliwa instalacja z remote repository
- [ ] Dokumentacja kompletna

---

**Kontakt:** Filip Jaworski | filip@example.com  
**Mentor:** Dawid  
**Data:** 31.12.2025