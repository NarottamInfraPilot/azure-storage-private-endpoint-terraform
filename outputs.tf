output "resource_group_name" {
  description = "Resource Group name"
  value       = azurerm_resource_group.rg.name
}

output "virtual_network_id" {
  description = "Virtual Network ID"
  value       = azurerm_virtual_network.vnet.id
}

output "private_subnet_id" {
  description = "Private endpoint subnet ID"
  value       = azurerm_subnet.private_endpoint_subnet.id
}

output "storage_account_name" {
  description = "Storage account name"
  value       = azurerm_storage_account.storage.name
}

output "private_endpoint_id" {
  description = "Private Endpoint ID"
  value       = azurerm_private_endpoint.storage_pe.id
}

output "private_dns_zone_id" {
  description = "Private DNS Zone ID"
  value       = azurerm_private_dns_zone.blob.id
}
