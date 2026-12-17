variable "name" {
  description = "Name of the Azure Bastion Host."
  type        = string
}

variable "location" {
  description = "Azure region for Azure Bastion."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group name."
  type        = string
}

variable "subnet_id" {
  description = "ID of the AzureBastionSubnet."
  type        = string
}

variable "sku" {
  description = "Azure Bastion SKU ('Basic' or 'Standard')."
  type        = string
  default     = "Standard"

  validation {
    condition     = contains(["Basic", "Standard"], var.sku)
    error_message = "Bastion SKU must be 'Basic' or 'Standard'."
  }
}

variable "scale_units" {
  description = "Number of scale units for Standard SKU (2-50)."
  type        = number
  default     = 2
}

variable "copy_paste_enabled" {
  description = "Allow copy/paste in Bastion sessions."
  type        = bool
  default     = true
}

variable "file_copy_enabled" {
  description = "Allow file copy (Standard SKU only; disable in strict environments)."
  type        = bool
  default     = false
}

variable "tunneling_enabled" {
  description = "Allow native SSH/RDP client tunneling via Azure CLI (Standard SKU only)."
  type        = bool
  default     = true
}

variable "zones" {
  description = "Availability zones for Bastion Public IP."
  type        = list(string)
  default     = []
}

variable "enable_diagnostics" {
  description = "Enable diagnostic settings forwarding to Log Analytics."
  type        = bool
  default     = false
}

variable "log_analytics_workspace_id" {
  description = "Log Analytics Workspace ID for Bastion audit logs (required when enable_diagnostics is true)."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags to apply to Bastion resources."
  type        = map(string)
  default     = {}
}
