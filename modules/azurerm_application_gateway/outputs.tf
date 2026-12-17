output "id" {
  description = "The ID of the Application Gateway."
  value       = azurerm_application_gateway.this.id
}

output "name" {
  description = "The name of the Application Gateway."
  value       = azurerm_application_gateway.this.name
}

output "public_ip_address" {
  description = "The Public IP address of the Application Gateway."
  value       = azurerm_public_ip.this.ip_address
}

output "backend_address_pool_id" {
  description = "The ID of the primary backend address pool for VMSS integration."
  value       = one(azurerm_application_gateway.this.backend_address_pool[*].id)
}

output "waf_policy_id" {
  description = "The ID of the Web Application Firewall Policy."
  value       = azurerm_web_application_firewall_policy.this.id
}
