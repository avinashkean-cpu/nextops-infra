output "id" {
  description = "The ID of the Linux Virtual Machine."
  value       = azurerm_linux_virtual_machine.this.id
}

output "name" {
  description = "The name of the Linux Virtual Machine."
  value       = azurerm_linux_virtual_machine.this.name
}

output "private_ip_address" {
  description = "The private IP address of the Virtual Machine."
  value       = azurerm_network_interface.this.private_ip_address
}

output "identity_principal_id" {
  description = "Principal ID of the VM System-Assigned Managed Identity."
  value       = azurerm_linux_virtual_machine.this.identity[0].principal_id
}
