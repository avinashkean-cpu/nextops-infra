project_name = "nextops"
location     = "eastus"

vnet_address_space = ["10.30.0.0/16"]

subnet_prefixes = {
  appgw             = ["10.30.1.0/24"]
  app               = ["10.30.2.0/24"]
  private_endpoints = ["10.30.3.0/24"]
  mgmt              = ["10.30.4.0/24"]
  bastion           = ["10.30.5.0/26"]
}

availability_zones         = ["1", "2", "3"]
log_retention_days         = 90
key_vault_sku              = "premium"
bastion_sku                = "Standard"
waf_mode                   = "Prevention"
appgw_min_capacity         = 2
appgw_max_capacity         = 10
vmss_sku                   = "Standard_D4s_v5"
vmss_min_instances         = 3
vmss_default_instances     = 3
vmss_max_instances         = 10
os_disk_type               = "Premium_LRS"
encryption_at_host_enabled = true
enable_mgmt_vm             = true

tags = {
  CostCenter  = "Production"
  Owner       = "PlatformTeam"
  Criticality = "High"
}
