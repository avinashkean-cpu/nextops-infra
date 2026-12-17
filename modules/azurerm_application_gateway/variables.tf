variable "name" {
  description = "Name of the Application Gateway."
  type        = string
}

variable "location" {
  description = "Azure region for the Application Gateway."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group name."
  type        = string
}

variable "subnet_id" {
  description = "ID of the dedicated Application Gateway subnet."
  type        = string
}

variable "waf_mode" {
  description = "WAF mode ('Detection' or 'Prevention')."
  type        = string
  default     = "Prevention"

  validation {
    condition     = contains(["Detection", "Prevention"], var.waf_mode)
    error_message = "WAF mode must be 'Detection' or 'Prevention'."
  }
}

variable "min_capacity" {
  description = "Minimum number of autoscaling capacity units."
  type        = number
  default     = 2
}

variable "max_capacity" {
  description = "Maximum number of autoscaling capacity units."
  type        = number
  default     = 10
}

variable "backend_port" {
  description = "Backend port on application instances."
  type        = number
  default     = 80
}

variable "health_probe_path" {
  description = "HTTP path for backend health probes."
  type        = string
  default     = "/health"
}

variable "zones" {
  description = "Availability zones for Application Gateway and Public IP."
  type        = list(string)
  default     = []
}

variable "enable_user_assigned_identity" {
  description = "Attach a User Assigned Managed Identity to the Application Gateway."
  type        = bool
  default     = false
}

variable "user_assigned_identity_id" {
  description = "User Assigned Managed Identity ID for fetching TLS certs from Key Vault."
  type        = string
  default     = null
}

variable "ssl_certificate_key_vault_secret_id" {
  description = "Optional Key Vault Secret ID containing the PFX TLS certificate (enables HTTPS + HTTP->HTTPS redirect)."
  type        = string
  default     = null
}

variable "enable_diagnostics" {
  description = "Enable diagnostic settings forwarding to Log Analytics."
  type        = bool
  default     = false
}

variable "log_analytics_workspace_id" {
  description = "Log Analytics Workspace ID for WAF and access logs (required when enable_diagnostics is true)."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags to apply to Application Gateway resources."
  type        = map(string)
  default     = {}
}
