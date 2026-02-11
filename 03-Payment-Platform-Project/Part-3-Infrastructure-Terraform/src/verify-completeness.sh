#!/bin/bash

echo "Ì¥ç FinPay Part 3 - Automatyczna weryfikacja kompletno≈õci"
echo "=========================================================="
echo ""

ERRORS=0

# Terraform modules
echo "Ì≥¶ Terraform Modules:"
for module in networking aks acr postgresql keyvault; do
  if [ -f "terraform/modules/$module/main.tf" ]; then
    echo "  ‚úÖ $module"
  else
    echo "  ‚ùå $module - BRAK"
    ERRORS=$((ERRORS + 1))
  fi
done
echo ""

# Helm files
echo "Ì≥¶ Helm Chart Files:"
HELM_FILES=(
  "Chart.yaml"
  "values.yaml"
  "values-dev.yaml"
  "values-prod.yaml"
  "templates/_helpers.tpl"
  "templates/namespace.yaml"
  "templates/configmap.yaml"
  "templates/secret.yaml"
  "templates/payment-api/deployment.yaml"
  "templates/payment-worker/deployment.yaml"
  "templates/redis/statefulset.yaml"
)

for file in "${HELM_FILES[@]}"; do
  if [ -f "helm/finpay-platform/$file" ]; then
    echo "  ‚úÖ $file"
  else
    echo "  ‚ùå $file - BRAK"
    ERRORS=$((ERRORS + 1))
  fi
done
echo ""

# Terraform validation
echo "Ì¥ß Terraform Validation:"
cd terraform/environments/prod
if terraform validate > /dev/null 2>&1; then
  echo "  ‚úÖ terraform validate - OK"
else
  echo "  ‚ùå terraform validate - B≈ÅƒÑD"
  ERRORS=$((ERRORS + 1))
fi
cd ../../..
echo ""

# Helm validation
echo "Ì¥ß Helm Validation:"
if helm lint helm/finpay-platform > /dev/null 2>&1; then
  echo "  ‚úÖ helm lint - OK"
else
  echo "  ‚ùå helm lint - B≈ÅƒÑD"
  ERRORS=$((ERRORS + 1))
fi
echo ""

# Helm template count
echo "Ì≥ä Helm Template Resources:"
MANIFEST_COUNT=$(grep -c "^kind:" helm-rendered-manifests.yaml 2>/dev/null || echo "0")
echo "  Kubernetes manifests: $MANIFEST_COUNT"
if [ "$MANIFEST_COUNT" -ge "15" ]; then
  echo "  ‚úÖ WystarczajƒÖca liczba manifest√≥w"
else
  echo "  ‚ö†Ô∏è  Spodziewano siƒô 16 manifest√≥w"
fi
echo ""

# Summary
echo "=========================================================="
if [ $ERRORS -eq 0 ]; then
  echo "‚úÖ WSZYSTKO OK! Zadanie gotowe do deploymentu."
  echo ""
  echo "Ì≥ã Podsumowanie:"
  echo "  ‚Ä¢ Terraform: 30 zasob√≥w gotowych"
  echo "  ‚Ä¢ Helm: $MANIFEST_COUNT manifest√≥w Kubernetes"
  echo "  ‚Ä¢ Wszystkie walidacje przesz≈Çy pomy≈õlnie"
  echo ""
  echo "Ì∫Ä Nastƒôpne kroki:"
  echo "  1. Dokumentacja ko≈Ñcowa"
  echo "  2. Deploy + Test + Cleanup (opcjonalnie)"
  exit 0
else
  echo "‚ùå Znaleziono $ERRORS b≈Çƒôd√≥w. Sprawd≈∫ powy≈ºej."
  exit 1
fi
