#!/bin/bash

echo "========================================="
echo "AZURE SUBSCRIPTION DIAGNOSTICS"
echo "========================================="
echo ""

echo "1. SUBSCRIPTION INFO:"
az account show

echo ""
echo "2. CONTAINER SERVICE PROVIDER:"
az provider show --namespace Microsoft.ContainerService

echo ""
echo "3. AVAILABLE AKS VERSIONS:"
az aks get-versions --location westeurope --output table

echo ""
echo "4. VM QUOTA:"
az vm list-usage --location westeurope --output table | head -20

echo ""
echo "5. POSTGRESQL SKUS:"
az postgres flexible-server list-skus --location westeurope --output table | head -10

echo ""
echo "6. CURRENT RESOURCES:"
az resource list --resource-group finpay-prod-rg --output table

