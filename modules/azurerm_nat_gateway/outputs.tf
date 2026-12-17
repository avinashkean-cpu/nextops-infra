output "id" {
  description = "The ID of the NAT Gateway."
  value       = azurerm_nat_gateway.this.id
}

output "public_ip_address" {
  description = "The static outbound Public IP address of the NAT Gateway."
  value       = azurerm_public_ip.this.ip_address
}
