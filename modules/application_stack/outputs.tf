output "resource_group_name" {
  description = "Name of the environment Resource Group."
  value       = module.resource_group.name
}

output "vnet_id" {
  description = "ID of the Virtual Network."
  value       = module.vnet.id
}

output "application_gateway_public_ip" {
  description = "Public IP address of the WAF-protected Application Gateway."
  value       = module.application_gateway.public_ip_address
}

output "vmss_id" {
  description = "ID of the application Virtual Machine Scale Set."
  value       = module.vmss.id
}

output "key_vault_uri" {
  description = "URI of the Azure Key Vault."
  value       = module.key_vault.vault_uri
}

output "bastion_dns_name" {
  description = "FQDN of Azure Bastion."
  value       = module.bastion.dns_name
}

output "nat_gateway_public_ip" {
  description = "Static outbound Public IP of the NAT Gateway."
  value       = module.nat_gateway.public_ip_address
}

output "log_analytics_workspace_id" {
  description = "Resource ID of the Log Analytics Workspace."
  value       = module.log_analytics.id
}

output "mgmt_vm_private_ip" {
  description = "Private IP of the optional management VM, if enabled."
  value       = try(module.mgmt_vm[0].private_ip_address, null)
}
