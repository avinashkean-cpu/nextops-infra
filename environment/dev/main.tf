module "app_stack" {
  source = "../../modules/application_stack"

  project_name                        = var.project_name
  environment                         = "dev"
  location                            = var.location
  vnet_address_space                  = var.vnet_address_space
  subnet_prefixes                     = var.subnet_prefixes
  availability_zones                  = var.availability_zones
  log_retention_days                  = var.log_retention_days
  bastion_sku                         = var.bastion_sku
  waf_mode                            = var.waf_mode
  appgw_min_capacity                  = var.appgw_min_capacity
  appgw_max_capacity                  = var.appgw_max_capacity
  vmss_sku                            = var.vmss_sku
  vmss_min_instances                  = var.vmss_min_instances
  vmss_default_instances              = var.vmss_default_instances
  vmss_max_instances                  = var.vmss_max_instances
  os_disk_type                        = var.os_disk_type
  encryption_at_host_enabled          = var.encryption_at_host_enabled
  enable_mgmt_vm                      = var.enable_mgmt_vm
  ssh_public_key                      = var.ssh_public_key
  ssl_certificate_key_vault_secret_id = var.ssl_certificate_key_vault_secret_id
  tags                                = var.tags
}
