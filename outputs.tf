output "resource_group_name" {
  description = "Resource group that holds the platform."
  value       = azurerm_resource_group.platform.name
}

output "aks_cluster_name" {
  description = "AKS cluster name."
  value       = module.aks.name
}

output "aks_node_resource_group" {
  description = "Resource group that AKS manages for its nodes."
  value       = module.aks.node_resource_group
}

output "aks_oidc_issuer_url" {
  description = "Issuer to trust when giving a workload its own Azure identity."
  value       = module.aks.oidc_issuer_url
}

output "key_vault_name" {
  description = "Key Vault for application secrets."
  value       = module.key_vault.name
}

output "policy_assignment_ids" {
  description = "Policy assignment IDs, for use in exemptions."
  value       = module.governance.policy_assignment_ids
}
