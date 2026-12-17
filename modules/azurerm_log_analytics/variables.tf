variable "name" {
  description = "Name of the Log Analytics Workspace."
  type        = string
}

variable "location" {
  description = "Azure region for the Log Analytics Workspace."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group name."
  type        = string
}

variable "sku" {
  description = "SKU of the Log Analytics Workspace."
  type        = string
  default     = "PerGB2018"
}

variable "retention_in_days" {
  description = "Workspace data retention in days (30 to 730)."
  type        = number
  default     = 90

  validation {
    condition     = var.retention_in_days >= 30 && var.retention_in_days <= 730
    error_message = "Retention in days must be between 30 and 730."
  }
}

variable "daily_quota_gb" {
  description = "Daily ingestion cap in GB (-1 for unlimited)."
  type        = number
  default     = -1
}

variable "internet_ingestion_enabled" {
  description = "Should Log Analytics Workspace support ingestion over the public internet?"
  type        = bool
  default     = true
}

variable "internet_query_enabled" {
  description = "Should Log Analytics Workspace support querying over the public internet?"
  type        = bool
  default     = true
}

variable "enable_security_solution" {
  description = "Deploy the Microsoft Security Insights Log Analytics solution."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags to apply to the Log Analytics resources."
  type        = map(string)
  default     = {}
}
