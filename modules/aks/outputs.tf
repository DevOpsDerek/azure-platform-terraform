output "name" {
  description = "Cluster name."
  value       = azurerm_kubernetes_cluster.this.name
}

output "node_resource_group" {
  description = "Resource group that AKS manages for the nodes."
  value       = azurerm_kubernetes_cluster.this.node_resource_group
}

output "oidc_issuer_url" {
  description = "Issuer to trust when giving a workload its own Azure identity."
  value       = azurerm_kubernetes_cluster.this.oidc_issuer_url
}
