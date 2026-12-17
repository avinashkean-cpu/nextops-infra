variable "name" {
  description = "Name of the Virtual Network."
  type        = string
}

variable "location" {
  description = "Azure region for the Virtual Network."
  type        = string
}

variable "resource_group_name" {
  description = "Name of the Resource Group."
  type        = string
}

variable "address_space" {
  description = "CIDR address spaces for the Virtual Network."
  type        = list(string)

  validation {
    condition     = length(var.address_space) > 0
    error_message = "At least one address space CIDR block must be provided."
  }
}

variable "dns_servers" {
  description = "Optional list of custom DNS server IPs."
  type        = list(string)
  default     = []
}

variable "ddos_protection_plan_id" {
  description = "Optional ID of an Azure DDoS Protection Plan."
  type        = string
  default     = null
}

variable "enable_diagnostics" {
  description = "Enable diagnostic settings forwarding to Log Analytics."
  type        = bool
  default     = false
}

variable "log_analytics_workspace_id" {
  description = "Log Analytics Workspace ID for VNet diagnostic settings (required when enable_diagnostics is true)."
  type        = string
  default     = null
}

variable "tags" {
  description = "Map of tags to assign to the Virtual Network."
  type        = map(string)
  default     = {}
}
