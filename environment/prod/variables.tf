variable "project_name" {
  description = "Short lowercase project identifier."
  type        = string
  default     = "nextops"
}

variable "location" {
  description = "Azure region for production environment."
  type        = string
  default     = "eastus"
}

variable "vnet_address_space" {
  description = "Virtual Network CIDR."
  type        = list(string)
}

variable "subnet_prefixes" {
  description = "Subnet CIDR map."
  type = object({
    appgw             = list(string)
    app               = list(string)
    private_endpoints = list(string)
    mgmt              = list(string)
    bastion           = list(string)
  })
}

variable "availability_zones" {
  description = "Availability zones for HA zone redundancy."
  type        = list(string)
  default     = ["1", "2", "3"]
}

variable "log_retention_days" {
  description = "Log Analytics retention in days."
  type        = number
  default     = 90
}

variable "ddos_protection_plan_id" {
  description = "Optional Azure DDoS Protection Standard Plan ID."
  type        = string
  default     = null
}

variable "key_vault_sku" {
  description = "Key Vault SKU ('standard' or 'premium')."
  type        = string
  default     = "premium"
}

variable "bastion_sku" {
  description = "Azure Bastion SKU."
  type        = string
  default     = "Standard"
}

variable "waf_mode" {
  description = "Application Gateway WAF mode."
  type        = string
  default     = "Prevention"
}

variable "appgw_min_capacity" {
  description = "Minimum Application Gateway capacity."
  type        = number
  default     = 2
}

variable "appgw_max_capacity" {
  description = "Maximum Application Gateway capacity."
  type        = number
  default     = 10
}

variable "vmss_sku" {
  description = "VMSS instance SKU."
  type        = string
  default     = "Standard_D4s_v5"
}

variable "vmss_min_instances" {
  description = "Minimum VMSS instances."
  type        = number
  default     = 3
}

variable "vmss_default_instances" {
  description = "Default VMSS instances."
  type        = number
  default     = 3
}

variable "vmss_max_instances" {
  description = "Maximum VMSS instances."
  type        = number
  default     = 10
}

variable "os_disk_type" {
  description = "OS disk storage type."
  type        = string
  default     = "Premium_LRS"
}

variable "encryption_at_host_enabled" {
  description = "Enable EncryptionAtHost on compute (requires Microsoft.Compute/EncryptionAtHost feature)."
  type        = bool
  default     = true
}

variable "enable_mgmt_vm" {
  description = "Deploy optional private management VM."
  type        = bool
  default     = true
}

variable "ssh_public_key" {
  description = "OpenSSH public key (pass via TF_VAR_ssh_public_key)."
  type        = string
}

variable "ssl_certificate_key_vault_secret_id" {
  description = "Key Vault secret ID for HTTPS TLS certificate."
  type        = string
  default     = null
}

variable "tags" {
  description = "Extra tags for production resources."
  type        = map(string)
  default     = {}
}
