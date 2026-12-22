output "node_subnet_id" {
  description = "ID of the subnet for AKS nodes."
  value       = azurerm_subnet.nodes.id
}
