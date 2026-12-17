variable "name" {
  description = "Name of the Subnet."
  type        = string
}

variable "resource_group_name" {
  description = "Name of the Resource Group."
  type        = string
}

variable "virtual_network_name" {
  description = "Name of the parent Virtual Network."
  type        = string
}

variable "address_prefixes" {
  description = "Address prefixes for the subnet."
  type        = list(string)
}

variable "service_endpoints" {
  description = "List of Azure service endpoints to enable on the subnet."
  type        = list(string)
  default     = []
}

variable "private_endpoint_network_policies" {
  description = "Enable or disable network policies for private endpoints on the subnet."
  type        = string
  default     = "NetworkSecurityGroupEnabled"

  validation {
    condition     = contains(["Disabled", "Enabled", "NetworkSecurityGroupEnabled", "RouteTableEnabled"], var.private_endpoint_network_policies)
    error_message = "Must be one of: Disabled, Enabled, NetworkSecurityGroupEnabled, RouteTableEnabled."
  }
}

variable "default_outbound_access_enabled" {
  description = "Enable implicit default outbound internet access (false recommended when using NAT Gateway or Firewall)."
  type        = bool
  default     = false
}

variable "delegation" {
  description = "Optional subnet delegation configuration."
  type = object({
    name         = string
    service_name = string
    actions      = list(string)
  })
  default = null
}
