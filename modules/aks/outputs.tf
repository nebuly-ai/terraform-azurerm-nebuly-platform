output "aks_id" {
  description = "The ID of the AKS cluster."
  value       = azurerm_kubernetes_cluster.main.id
}
output "aks_name" {
  description = "The name of the AKS cluster."
  value       = azurerm_kubernetes_cluster.main.name
}
output "oidc_issuer_url" {
  description = "The OIDC issuer URL of the cluster."
  value       = azurerm_kubernetes_cluster.main.oidc_issuer_url
}
output "cluster_identity" {
  description = "The identity of the cluster control plane."
  value       = try(azurerm_kubernetes_cluster.main.identity[0], null)
}
output "kubelet_identity" {
  description = "The identity used by the nodes."
  value       = azurerm_kubernetes_cluster.main.kubelet_identity
}
output "key_vault_secrets_provider" {
  description = "The Key Vault secrets provider add-on, including its identity."
  value       = try(azurerm_kubernetes_cluster.main.key_vault_secrets_provider[0], null)
}
output "web_app_routing_identity" {
  description = "The identity of the web app routing add-on. Empty if the add-on is disabled."
  value       = try(azurerm_kubernetes_cluster.main.web_app_routing[0].web_app_routing_identity, [])
}
