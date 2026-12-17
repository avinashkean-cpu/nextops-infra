output "id" {
  description = "The ID of the Linux Virtual Machine Scale Set."
  value       = azurerm_linux_virtual_machine_scale_set.this.id
}

output "name" {
  description = "The name of the Linux Virtual Machine Scale Set."
  value       = azurerm_linux_virtual_machine_scale_set.this.name
}

output "identity_principal_id" {
  description = "Principal ID of the VMSS System-Assigned Managed Identity."
  value       = azurerm_linux_virtual_machine_scale_set.this.identity[0].principal_id
}

output "autoscale_setting_id" {
  description = "The ID of the Autoscale Setting."
  value       = azurerm_monitor_autoscale_setting.this.id
}
