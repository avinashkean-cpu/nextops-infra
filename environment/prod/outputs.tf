output "resource_group_name" {
  description = "Name of the prod Resource Group."
  value       = module.app_stack.resource_group_name
}

output "application_gateway_public_ip" {
  description = "Public IP address of the WAF Application Gateway."
  value       = module.app_stack.application_gateway_public_ip
}

output "vmss_id" {
  description = "ID of the application VMSS."
  value       = module.app_stack.vmss_id
}

output "key_vault_uri" {
  description = "URI of the Azure Key Vault."
  value       = module.app_stack.key_vault_uri
}

output "bastion_dns_name" {
  description = "FQDN of Azure Bastion."
  value       = module.app_stack.bastion_dns_name
}

output "nat_gateway_public_ip" {
  description = "Static outbound IP of the NAT Gateway."
  value       = module.app_stack.nat_gateway_public_ip
}

output "mgmt_vm_private_ip" {
  description = "Private IP of the management VM, if enabled."
  value       = module.app_stack.mgmt_vm_private_ip
}
