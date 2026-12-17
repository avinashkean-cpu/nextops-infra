locals {
  name_prefix = "${var.project_name}-${var.environment}"

  common_tags = merge(
    {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "Terraform"
      Security    = "Hardened"
    },
    var.tags
  )

  # Standard Azure Bastion NSG rules required by Microsoft Azure control plane
  bastion_nsg_rules = [
    {
      name                       = "AllowHttpsInbound"
      priority                   = 100
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "443"
      source_address_prefix      = "Internet"
      destination_address_prefix = "*"
      description                = "Allow HTTPS inbound for Bastion portal access"
    },
    {
      name                       = "AllowGatewayManagerInbound"
      priority                   = 110
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "443"
      source_address_prefix      = "GatewayManager"
      destination_address_prefix = "*"
      description                = "Allow Azure GatewayManager control plane"
    },
    {
      name                       = "AllowAzureLoadBalancerInbound"
      priority                   = 120
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "443"
      source_address_prefix      = "AzureLoadBalancer"
      destination_address_prefix = "*"
      description                = "Allow Azure Load Balancer health probes"
    },
    {
      name                       = "AllowBastionHostCommunication"
      priority                   = 130
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "*"
      source_port_range          = "*"
      destination_port_ranges    = ["8080", "5701"]
      source_address_prefix      = "VirtualNetwork"
      destination_address_prefix = "VirtualNetwork"
      description                = "Allow Bastion data plane communication"
    },
    {
      name                       = "DenyAllInbound"
      priority                   = 4096
      direction                  = "Inbound"
      access                     = "Deny"
      protocol                   = "*"
      source_port_range          = "*"
      destination_port_range     = "*"
      source_address_prefix      = "*"
      destination_address_prefix = "*"
      description                = "Explicit deny all other inbound traffic"
    },
    {
      name                       = "AllowSshRdpOutbound"
      priority                   = 100
      direction                  = "Outbound"
      access                     = "Allow"
      protocol                   = "*"
      source_port_range          = "*"
      destination_port_ranges    = ["22", "3389"]
      source_address_prefix      = "*"
      destination_address_prefix = "VirtualNetwork"
      description                = "Allow Bastion SSH/RDP to internal VNet"
    },
    {
      name                       = "AllowAzureCloudOutbound"
      priority                   = 110
      direction                  = "Outbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "443"
      source_address_prefix      = "*"
      destination_address_prefix = "AzureCloud"
      description                = "Allow Bastion diagnostics/telemetry to AzureCloud"
    },
    {
      name                       = "AllowBastionCommunicationOutbound"
      priority                   = 120
      direction                  = "Outbound"
      access                     = "Allow"
      protocol                   = "*"
      source_port_range          = "*"
      destination_port_ranges    = ["8080", "5701"]
      source_address_prefix      = "VirtualNetwork"
      destination_address_prefix = "VirtualNetwork"
      description                = "Allow Bastion data plane outbound"
    },
    {
      name                       = "AllowGetSessionInformation"
      priority                   = 130
      direction                  = "Outbound"
      access                     = "Allow"
      protocol                   = "*"
      source_port_range          = "*"
      destination_port_range     = "80"
      source_address_prefix      = "*"
      destination_address_prefix = "Internet"
      description                = "Allow certificate CRL verification"
    },
    {
      name                       = "DenyAllOutbound"
      priority                   = 4096
      direction                  = "Outbound"
      access                     = "Deny"
      protocol                   = "*"
      source_port_range          = "*"
      destination_port_range     = "*"
      source_address_prefix      = "*"
      destination_address_prefix = "*"
      description                = "Explicit deny all other outbound traffic"
    }
  ]
}

resource "random_string" "kv_suffix" {
  length  = 5
  special = false
  upper   = false
}

# 1. Resource Group
module "resource_group" {
  source = "../azurerm_resource_group"

  name     = "rg-${local.name_prefix}"
  location = var.location
  tags     = local.common_tags
}

# 2. Centralized Security & Telemetry Log Analytics Workspace
module "log_analytics" {
  source = "../azurerm_log_analytics"

  name                       = "law-${local.name_prefix}-${random_string.kv_suffix.result}"
  location                   = var.location
  resource_group_name        = module.resource_group.name
  retention_in_days          = var.log_retention_days
  enable_security_solution   = true
  internet_ingestion_enabled = true
  internet_query_enabled     = true
  tags                       = local.common_tags
}

# 3. Virtual Network
module "vnet" {
  source = "../azurerm_virtual_network"

  name                       = "vnet-${local.name_prefix}"
  location                   = var.location
  resource_group_name        = module.resource_group.name
  address_space              = var.vnet_address_space
  ddos_protection_plan_id    = var.ddos_protection_plan_id
  enable_diagnostics         = true
  log_analytics_workspace_id = module.log_analytics.id
  tags                       = local.common_tags
}

# 4. Segmented Subnets
module "subnet_appgw" {
  source = "../azurerm_subnet"

  name                              = "snet-appgw"
  resource_group_name               = module.resource_group.name
  virtual_network_name              = module.vnet.name
  address_prefixes                  = var.subnet_prefixes.appgw
  default_outbound_access_enabled   = true
  private_endpoint_network_policies = "NetworkSecurityGroupEnabled"
}

module "subnet_app" {
  source = "../azurerm_subnet"

  name                              = "snet-app"
  resource_group_name               = module.resource_group.name
  virtual_network_name              = module.vnet.name
  address_prefixes                  = var.subnet_prefixes.app
  service_endpoints                 = ["Microsoft.KeyVault", "Microsoft.Storage"]
  default_outbound_access_enabled   = false
  private_endpoint_network_policies = "NetworkSecurityGroupEnabled"
}

module "subnet_private_endpoints" {
  source = "../azurerm_subnet"

  name                              = "snet-pe"
  resource_group_name               = module.resource_group.name
  virtual_network_name              = module.vnet.name
  address_prefixes                  = var.subnet_prefixes.private_endpoints
  default_outbound_access_enabled   = false
  private_endpoint_network_policies = "NetworkSecurityGroupEnabled"
}

module "subnet_mgmt" {
  source = "../azurerm_subnet"

  name                              = "snet-mgmt"
  resource_group_name               = module.resource_group.name
  virtual_network_name              = module.vnet.name
  address_prefixes                  = var.subnet_prefixes.mgmt
  service_endpoints                 = ["Microsoft.KeyVault"]
  default_outbound_access_enabled   = false
  private_endpoint_network_policies = "NetworkSecurityGroupEnabled"
}

module "subnet_bastion" {
  source = "../azurerm_subnet"

  name                              = "AzureBastionSubnet"
  resource_group_name               = module.resource_group.name
  virtual_network_name              = module.vnet.name
  address_prefixes                  = var.subnet_prefixes.bastion
  default_outbound_access_enabled   = true
  private_endpoint_network_policies = "Disabled"
}

# 5. Zero-Trust Network Security Groups
module "nsg_appgw" {
  source = "../azurerm_network_security_group"

  name                       = "nsg-appgw-${local.name_prefix}"
  location                   = var.location
  resource_group_name        = module.resource_group.name
  associate_subnet           = true
  subnet_id                  = module.subnet_appgw.id
  enable_diagnostics         = true
  log_analytics_workspace_id = module.log_analytics.id
  tags                       = local.common_tags

  security_rules = [
    {
      name                       = "AllowGatewayManager"
      priority                   = 100
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "65200-65535"
      source_address_prefix      = "GatewayManager"
      destination_address_prefix = "*"
      description                = "Required by Azure Application Gateway v2 control plane"
    },
    {
      name                       = "AllowHttpsInbound"
      priority                   = 110
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "443"
      source_address_prefix      = "Internet"
      destination_address_prefix = "*"
      description                = "Allow HTTPS ingress to WAF"
    },
    {
      name                       = "AllowHttpInbound"
      priority                   = 120
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "80"
      source_address_prefix      = "Internet"
      destination_address_prefix = "*"
      description                = "Allow HTTP ingress for redirect or dev testing"
    },
    {
      name                       = "AllowAzureLoadBalancer"
      priority                   = 130
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "*"
      source_port_range          = "*"
      destination_port_range     = "*"
      source_address_prefix      = "AzureLoadBalancer"
      destination_address_prefix = "*"
      description                = "Allow Azure Load Balancer health probes"
    },
    {
      name                       = "DenyAllInbound"
      priority                   = 4096
      direction                  = "Inbound"
      access                     = "Deny"
      protocol                   = "*"
      source_port_range          = "*"
      destination_port_range     = "*"
      source_address_prefix      = "*"
      destination_address_prefix = "*"
      description                = "Deny all other inbound traffic"
    }
  ]
}

module "nsg_app" {
  source = "../azurerm_network_security_group"

  name                       = "nsg-app-${local.name_prefix}"
  location                   = var.location
  resource_group_name        = module.resource_group.name
  associate_subnet           = true
  subnet_id                  = module.subnet_app.id
  enable_diagnostics         = true
  log_analytics_workspace_id = module.log_analytics.id
  tags                       = local.common_tags

  security_rules = [
    {
      name                       = "AllowAppTrafficFromAppGw"
      priority                   = 100
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = tostring(var.app_backend_port)
      source_address_prefixes    = var.subnet_prefixes.appgw
      destination_address_prefix = "*"
      description                = "Allow application traffic only from Application Gateway subnet"
    },
    {
      name                       = "AllowSshFromBastionAndMgmt"
      priority                   = 110
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "22"
      source_address_prefixes    = concat(var.subnet_prefixes.bastion, var.subnet_prefixes.mgmt)
      destination_address_prefix = "*"
      description                = "Allow SSH only from Azure Bastion or management subnet"
    },
    {
      name                       = "DenyAllInbound"
      priority                   = 4096
      direction                  = "Inbound"
      access                     = "Deny"
      protocol                   = "*"
      source_port_range          = "*"
      destination_port_range     = "*"
      source_address_prefix      = "*"
      destination_address_prefix = "*"
      description                = "Deny all other inbound traffic"
    }
  ]
}

module "nsg_pe" {
  source = "../azurerm_network_security_group"

  name                       = "nsg-pe-${local.name_prefix}"
  location                   = var.location
  resource_group_name        = module.resource_group.name
  associate_subnet           = true
  subnet_id                  = module.subnet_private_endpoints.id
  enable_diagnostics         = true
  log_analytics_workspace_id = module.log_analytics.id
  tags                       = local.common_tags

  security_rules = [
    {
      name                       = "AllowHttpsFromInternalSubnets"
      priority                   = 100
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "443"
      source_address_prefixes    = concat(var.subnet_prefixes.app, var.subnet_prefixes.mgmt, var.subnet_prefixes.appgw)
      destination_address_prefix = "*"
      description                = "Allow TLS traffic to Private Endpoints from internal subnets"
    },
    {
      name                       = "DenyAllInbound"
      priority                   = 4096
      direction                  = "Inbound"
      access                     = "Deny"
      protocol                   = "*"
      source_port_range          = "*"
      destination_port_range     = "*"
      source_address_prefix      = "*"
      destination_address_prefix = "*"
      description                = "Deny all other inbound traffic"
    }
  ]
}

module "nsg_mgmt" {
  source = "../azurerm_network_security_group"

  name                       = "nsg-mgmt-${local.name_prefix}"
  location                   = var.location
  resource_group_name        = module.resource_group.name
  associate_subnet           = true
  subnet_id                  = module.subnet_mgmt.id
  enable_diagnostics         = true
  log_analytics_workspace_id = module.log_analytics.id
  tags                       = local.common_tags

  security_rules = [
    {
      name                       = "AllowSshFromBastion"
      priority                   = 100
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "22"
      source_address_prefixes    = var.subnet_prefixes.bastion
      destination_address_prefix = "*"
      description                = "Allow SSH only from Azure Bastion subnet"
    },
    {
      name                       = "DenyAllInbound"
      priority                   = 4096
      direction                  = "Inbound"
      access                     = "Deny"
      protocol                   = "*"
      source_port_range          = "*"
      destination_port_range     = "*"
      source_address_prefix      = "*"
      destination_address_prefix = "*"
      description                = "Deny all other inbound traffic"
    }
  ]
}

module "nsg_bastion" {
  source = "../azurerm_network_security_group"

  name                       = "nsg-bastion-${local.name_prefix}"
  location                   = var.location
  resource_group_name        = module.resource_group.name
  associate_subnet           = true
  subnet_id                  = module.subnet_bastion.id
  enable_diagnostics         = true
  log_analytics_workspace_id = module.log_analytics.id
  security_rules             = local.bastion_nsg_rules
  tags                       = local.common_tags
}

# 6. NAT Gateway for controlled deterministic outbound internet
module "nat_gateway" {
  source = "../azurerm_nat_gateway"

  name                = "nat-${local.name_prefix}"
  location            = var.location
  resource_group_name = module.resource_group.name
  zones               = length(var.availability_zones) > 0 ? [var.availability_zones[0]] : []
  tags                = local.common_tags

  subnet_ids = {
    app  = module.subnet_app.id
    mgmt = module.subnet_mgmt.id
  }
}

# 7. Private DNS Zone for Key Vault Private Endpoint
resource "azurerm_private_dns_zone" "key_vault" {
  name                = "privatelink.vaultcore.azure.net"
  resource_group_name = module.resource_group.name
  tags                = local.common_tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "key_vault" {
  name                  = "link-kv-${local.name_prefix}"
  resource_group_name   = module.resource_group.name
  private_dns_zone_name = azurerm_private_dns_zone.key_vault.name
  virtual_network_id    = module.vnet.id
  registration_enabled  = false
  tags                  = local.common_tags
}

# 8. Azure Key Vault (RBAC + Purge Protection + Private Endpoint)
module "key_vault" {
  source = "../azurerm_key_vault"

  name                          = substr("kv-${replace(local.name_prefix, "-", "")}-${random_string.kv_suffix.result}", 0, 24)
  location                      = var.location
  resource_group_name           = module.resource_group.name
  sku_name                      = var.key_vault_sku
  purge_protection_enabled      = true
  soft_delete_retention_days    = 90
  public_network_access_enabled = var.key_vault_public_network_access_enabled
  allowed_subnet_ids            = [module.subnet_app.id, module.subnet_mgmt.id]
  enable_private_endpoint       = true
  private_endpoint_subnet_id    = module.subnet_private_endpoints.id
  enable_private_dns_zone       = true
  private_dns_zone_id           = azurerm_private_dns_zone.key_vault.id
  enable_diagnostics            = true
  log_analytics_workspace_id    = module.log_analytics.id
  tags                          = local.common_tags

  depends_on = [azurerm_private_dns_zone_virtual_network_link.key_vault]
}

# 9. User-Assigned Managed Identity for Application Gateway -> Key Vault TLS Cert Access
resource "azurerm_user_assigned_identity" "appgw" {
  name                = "id-appgw-${local.name_prefix}"
  location            = var.location
  resource_group_name = module.resource_group.name
  tags                = local.common_tags
}

resource "azurerm_role_assignment" "appgw_kv_secrets_user" {
  scope                = module.key_vault.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_user_assigned_identity.appgw.principal_id
}

# 10. Azure Bastion (Zero-Public-IP Administrative Access)
module "bastion" {
  source = "../azurerm_bastion"

  name                       = "bas-${local.name_prefix}"
  location                   = var.location
  resource_group_name        = module.resource_group.name
  subnet_id                  = module.subnet_bastion.id
  sku                        = var.bastion_sku
  file_copy_enabled          = false
  tunneling_enabled          = var.bastion_sku == "Standard"
  zones                      = var.availability_zones
  enable_diagnostics         = true
  log_analytics_workspace_id = module.log_analytics.id
  tags                       = local.common_tags

  depends_on = [module.nsg_bastion]
}

# 11. Application Gateway with WAF v2 (OWASP 3.2 + Autoscaling)
module "application_gateway" {
  source = "../azurerm_application_gateway"

  name                                = "agw-${local.name_prefix}"
  location                            = var.location
  resource_group_name                 = module.resource_group.name
  subnet_id                           = module.subnet_appgw.id
  waf_mode                            = var.waf_mode
  min_capacity                        = var.appgw_min_capacity
  max_capacity                        = var.appgw_max_capacity
  backend_port                        = var.app_backend_port
  health_probe_path                   = "/health"
  zones                               = var.availability_zones
  enable_user_assigned_identity       = true
  user_assigned_identity_id           = azurerm_user_assigned_identity.appgw.id
  ssl_certificate_key_vault_secret_id = var.ssl_certificate_key_vault_secret_id
  enable_diagnostics                  = true
  log_analytics_workspace_id          = module.log_analytics.id
  tags                                = local.common_tags

  depends_on = [
    module.nsg_appgw,
    azurerm_role_assignment.appgw_kv_secrets_user
  ]
}

# 12. Scalable Hardened Linux VMSS Application Tier
module "vmss" {
  source = "../azurerm_vmss"

  name                                 = "vmss-${local.name_prefix}"
  location                             = var.location
  resource_group_name                  = module.resource_group.name
  subnet_id                            = module.subnet_app.id
  network_security_group_id            = module.nsg_app.id
  application_gateway_backend_pool_ids = [module.application_gateway.backend_address_pool_id]
  sku                                  = var.vmss_sku
  min_instances                        = var.vmss_min_instances
  default_instances                    = var.vmss_default_instances
  max_instances                        = var.vmss_max_instances
  zones                                = var.availability_zones
  admin_username                       = var.admin_username
  ssh_public_key                       = var.ssh_public_key
  os_disk_type                         = var.os_disk_type
  encryption_at_host_enabled           = var.encryption_at_host_enabled
  enable_monitor_agent                 = true
  tags                                 = local.common_tags

  custom_data = templatefile("${path.module}/cloud-init.yaml.tftpl", {
    project_name = var.project_name
    environment  = var.environment
  })

  depends_on = [module.nat_gateway]
}

# Grant VMSS Managed Identity least-privilege access to Key Vault secrets
resource "azurerm_role_assignment" "vmss_kv_secrets_user" {
  scope                = module.key_vault.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = module.vmss.identity_principal_id
}

# 13. Optional Private Operations/Management VM (accessed via Azure Bastion only)
module "mgmt_vm" {
  count  = var.enable_mgmt_vm ? 1 : 0
  source = "../azurerm_virtual_machine"

  name                       = "vm-mgmt-${local.name_prefix}"
  location                   = var.location
  resource_group_name        = module.resource_group.name
  subnet_id                  = module.subnet_mgmt.id
  vm_size                    = var.mgmt_vm_size
  zone                       = length(var.availability_zones) > 0 ? var.availability_zones[0] : null
  admin_username             = var.admin_username
  ssh_public_key             = var.ssh_public_key
  encryption_at_host_enabled = var.encryption_at_host_enabled
  enable_monitor_agent       = true
  tags                       = local.common_tags

  depends_on = [module.nat_gateway]
}
