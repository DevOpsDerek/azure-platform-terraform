output "name" {
  description = "Vault name."
  value       = azurerm_key_vault.this.name
}

output "id" {
  description = "Vault ID, for role assignments."
  value       = azurerm_key_vault.this.id
}
