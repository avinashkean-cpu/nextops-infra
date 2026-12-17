variable "project_name" {
  description = "Short lowercase project identifier."
  type        = string
  default     = "nextops"
}

variable "location" {
  description = "Azure region for QA environment."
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
  description = "Availability zones."
  type        = list(string)
  default     = ["1", "2"]
}

variable "log_retention_days" {
  description = "Log Analytics retention in days."
  type        = number
  default     = 60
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
  default     = 5
}

variable "vmss_sku" {
  description = "VMSS instance SKU."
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
  default     = 5
}

variable "os_disk_type" {
  description = "OS disk storage type."
  type        = string
  default     = "Premium_LRS"
}

variable "encryption_at_host_enabled" {
  description = "Enable EncryptionAtHost on compute."
  type        = bool
  default     = false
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
  description = "Optional Key Vault secret ID for HTTPS TLS certificate."
  type        = string
  default     = null
}

variable "tags" {
  description = "Extra tags for QA resources."
  type        = map(string)
  default     = {}
}
