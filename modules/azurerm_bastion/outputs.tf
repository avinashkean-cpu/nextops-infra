output "id" {
  description = "The ID of the Azure Bastion Host."
  value       = azurerm_bastion_host.this.id
}

output "name" {
  description = "The name of the Azure Bastion Host."
  value       = azurerm_bastion_host.this.name
}

output "dns_name" {
  description = "The FQDN of the Azure Bastion Host."
  value       = azurerm_bastion_host.this.dns_name
}

output "public_ip_address" {
  description = "The Public IP address of Azure Bastion."
  value       = azurerm_public_ip.this.ip_address
}
