output "cluster_id" {
  value       = azurerm_kubernetes_cluster.main.id
  description = "ID of the AKS cluster"
}

output "cluster_name" {
  value       = azurerm_kubernetes_cluster.main.name
  description = "Name of the AKS cluster"
}

output "kube_config" {
  value       = azurerm_kubernetes_cluster.main.kube_config_raw
  description = "Raw kubeconfig"
  sensitive   = true
}

output "cluster_fqdn" {
  value       = azurerm_kubernetes_cluster.main.fqdn
  description = "FQDN of the AKS cluster"
}

output "private_fqdn" {
  value       = azurerm_kubernetes_cluster.main.private_fqdn
  description = "Private FQDN of the AKS cluster"
}

output "identity_principal_id" {
  value       = azurerm_user_assigned_identity.aks.principal_id
  description = "Principal ID of the AKS identity"
}