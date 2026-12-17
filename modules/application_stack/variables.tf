variable "project_name" {
  description = "Short lowercase project identifier used in resource naming."
  type        = string
  default     = "nextops"

  validation {
    condition     = can(regex("^[a-z0-9]{2,10}$", var.project_name))
    error_message = "project_name must be 2-10 lowercase alphanumeric characters."
  }
}

variable "environment" {
  description = "Deployment environment ('dev', 'qa', or 'prod')."
  type        = string

  validation {
    condition     = contains(["dev", "qa", "prod"], var.environment)
    error_message = "Environment must be one of: dev, qa, prod."
  }
}

variable "location" {
  description = "Azure region for the environment."
  type        = string
}

variable "vnet_address_space" {
  description = "Virtual Network CIDR address space."
  type        = list(string)
}

variable "subnet_prefixes" {
  description = "CIDR prefixes for each segmented subnet."
  type = object({
    appgw             = list(string)
    app               = list(string)
    private_endpoints = list(string)
    mgmt              = list(string)
    bastion           = list(string)
  })
}

variable "availability_zones" {
  description = "Availability zones for zone-redundant resources."
  type        = list(string)
  default     = []
}

variable "log_retention_days" {
  description = "Log Analytics retention in days."
  type        = number
  default     = 90
}

variable "ddos_protection_plan_id" {
  description = "Optional Azure DDoS Protection Plan ID."
  type        = string
  default     = null
}

variable "key_vault_sku" {
  description = "Key Vault SKU ('standard' or 'premium')."
  type        = string
  default     = "standard"
}

variable "key_vault_public_network_access_enabled" {
  description = "Allow public network access to Key Vault (false recommended)."
  type        = bool
  default     = false
}

variable "bastion_sku" {
  description = "Azure Bastion SKU ('Basic' or 'Standard')."
  type        = string
  default     = "Standard"
}

variable "waf_mode" {
  description = "Application Gateway WAF mode ('Detection' or 'Prevention')."
  type        = string
  default     = "Prevention"
}

variable "appgw_min_capacity" {
  description = "Minimum Application Gateway capacity units."
  type        = number
  default     = 2
}

variable "appgw_max_capacity" {
  description = "Maximum Application Gateway capacity units."
  type        = number
  default     = 10
}

variable "app_backend_port" {
  description = "Backend HTTP port on VMSS instances."
  type        = number
  default     = 80
}

variable "ssl_certificate_key_vault_secret_id" {
  description = "Optional Key Vault secret ID for Application Gateway HTTPS certificate."
  type        = string
  default     = null
}

variable "vmss_sku" {
  description = "VM size for VMSS instances."
  type        = string
  default     = "Standard_D2s_v5"
}

variable "vmss_min_instances" {
  description = "Minimum VMSS instances."
  type        = number
  default     = 2
}

variable "vmss_default_instances" {
  description = "Default VMSS instances."
  type        = number
  default     = 2
}

variable "vmss_max_instances" {
  description = "Maximum VMSS instances."
  type        = number
  default     = 6
}

variable "os_disk_type" {
  description = "OS disk storage account type for VMSS."
  type        = string
  default     = "Premium_LRS"
}

variable "encryption_at_host_enabled" {
  description = "Enable EncryptionAtHost on compute instances."
  type        = bool
  default     = false
}

variable "admin_username" {
  description = "Admin SSH username."
  type        = string
  default     = "azureuser"
}

variable "ssh_public_key" {
  description = "SSH public key for Linux compute instances."
  type        = string

  validation {
    condition     = can(regex("^(ssh-rsa|ssh-ed25519|ecdsa-sha2-nistp256) ", var.ssh_public_key))
    error_message = "ssh_public_key must be a valid OpenSSH public key (ssh-rsa, ssh-ed25519, or ecdsa-sha2-nistp256)."
  }
}

variable "enable_mgmt_vm" {
  description = "Deploy a private management/operations VM in snet-mgmt."
  type        = bool
  default     = false
}

variable "mgmt_vm_size" {
  description = "VM size for the optional management VM."
  type        = string
  default     = "Standard_B2s"
}

variable "tags" {
  description = "Additional tags applied to all resources."
  type        = map(string)
  default     = {}
}
