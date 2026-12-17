variable "name" {
  description = "Globally unique name of the Azure Key Vault (3-24 chars, alphanumeric and hyphens)."
  type        = string

  validation {
    condition     = can(regex("^[a-zA-Z][a-zA-Z0-9-]{1,22}[a-zA-Z0-9]$", var.name))
    error_message = "Key Vault name must be 3-24 characters, start with a letter, end with alphanumeric, and contain only letters, digits, or hyphens."
  }
}

variable "location" {
  description = "Azure region for the Key Vault."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group name."
  type        = string
}

variable "tenant_id" {
  description = "Optional Azure AD tenant ID (defaults to current client tenant)."
  type        = string
  default     = null
}

variable "sku_name" {
  description = "Key Vault SKU ('standard' or 'premium')."
  type        = string
  default     = "standard"

  validation {
    condition     = contains(["standard", "premium"], var.sku_name)
    error_message = "SKU must be 'standard' or 'premium'."
  }
}

variable "purge_protection_enabled" {
  description = "Enable purge protection (recommended true for all environments)."
  type        = bool
  default     = true
}

variable "soft_delete_retention_days" {
  description = "Soft-delete retention period in days (7 to 90)."
  type        = number
  default     = 90

  validation {
    condition     = var.soft_delete_retention_days >= 7 && var.soft_delete_retention_days <= 90
    error_message = "Soft delete retention days must be between 7 and 90."
  }
}

variable "public_network_access_enabled" {
  description = "Whether public network access is allowed (false recommended when using Private Endpoints)."
  type        = bool
  default     = false
}

variable "allowed_ip_ranges" {
  description = "List of trusted IPv4 CIDR ranges permitted in Key Vault network ACLs."
  type        = list(string)
  default     = []
}

variable "allowed_subnet_ids" {
  description = "List of subnet IDs permitted in Key Vault network ACLs."
  type        = list(string)
  default     = []
}

variable "enable_private_endpoint" {
  description = "Deploy a Private Endpoint for Key Vault."
  type        = bool
  default     = false
}

variable "private_endpoint_subnet_id" {
  description = "Subnet ID for Key Vault Private Endpoint (required when enable_private_endpoint is true)."
  type        = string
  default     = null
}

variable "enable_private_dns_zone" {
  description = "Register Private Endpoint with Private DNS Zone."
  type        = bool
  default     = false
}

variable "private_dns_zone_id" {
  description = "Private DNS Zone ID (privatelink.vaultcore.azure.net) when enable_private_dns_zone is true."
  type        = string
  default     = null
}

variable "enable_diagnostics" {
  description = "Enable diagnostic settings forwarding to Log Analytics."
  type        = bool
  default     = false
}

variable "log_analytics_workspace_id" {
  description = "Log Analytics Workspace ID for Key Vault audit logs (required when enable_diagnostics is true)."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags to assign to Key Vault resources."
  type        = map(string)
  default     = {}
}
