project_name = "nextops"
location     = "eastus"

vnet_address_space = ["10.10.0.0/16"]

subnet_prefixes = {
  appgw             = ["10.10.1.0/24"]
  app               = ["10.10.2.0/24"]
  private_endpoints = ["10.10.3.0/24"]
  mgmt              = ["10.10.4.0/24"]
  bastion           = ["10.10.5.0/26"]
}

availability_zones         = []
log_retention_days         = 30
bastion_sku                = "Basic"
waf_mode                   = "Detection"
appgw_min_capacity         = 1
appgw_max_capacity         = 3
vmss_sku                   = "Standard_B2s"
vmss_min_instances         = 1
vmss_default_instances     = 1
vmss_max_instances         = 3
os_disk_type               = "StandardSSD_LRS"
encryption_at_host_enabled = false
enable_mgmt_vm             = true

tags = {
  CostCenter = "Engineering-Dev"
  Owner      = "PlatformTeam"
}
