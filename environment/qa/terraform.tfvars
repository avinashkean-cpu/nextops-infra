project_name = "nextops"
location     = "eastus"

vnet_address_space = ["10.20.0.0/16"]

subnet_prefixes = {
  appgw             = ["10.20.1.0/24"]
  app               = ["10.20.2.0/24"]
  private_endpoints = ["10.20.3.0/24"]
  mgmt              = ["10.20.4.0/24"]
  bastion           = ["10.20.5.0/26"]
}

availability_zones         = ["1", "2"]
log_retention_days         = 60
bastion_sku                = "Standard"
waf_mode                   = "Prevention"
appgw_min_capacity         = 2
appgw_max_capacity         = 5
vmss_sku                   = "Standard_D2s_v5"
vmss_min_instances         = 2
vmss_default_instances     = 2
vmss_max_instances         = 5
os_disk_type               = "Premium_LRS"
encryption_at_host_enabled = false
enable_mgmt_vm             = true

tags = {
  CostCenter = "Engineering-QA"
  Owner      = "PlatformTeam"
}
