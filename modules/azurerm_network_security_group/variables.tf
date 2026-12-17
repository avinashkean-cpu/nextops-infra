variable "name" {
  description = "Name of the Network Security Group."
  type        = string
}

variable "location" {
  description = "Azure region for the NSG."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group name."
  type        = string
}

variable "associate_subnet" {
  description = "Whether to associate this NSG with subnet_id."
  type        = bool
  default     = false
}

variable "subnet_id" {
  description = "Subnet ID to associate with this NSG (required when associate_subnet is true)."
  type        = string
  default     = null
}

variable "security_rules" {
  description = "List of NSG rules to enforce."
  type = list(object({
    name                         = string
    priority                     = number
    direction                    = string
    access                       = string
    protocol                     = string
    source_port_range            = optional(string)
    destination_port_range       = optional(string)
    destination_port_ranges      = optional(list(string))
    source_address_prefix        = optional(string)
    source_address_prefixes      = optional(list(string))
    destination_address_prefix   = optional(string)
    destination_address_prefixes = optional(list(string))
    description                  = optional(string)
  }))
  default = []
}

variable "enable_diagnostics" {
  description = "Enable diagnostic settings forwarding to Log Analytics."
  type        = bool
  default     = false
}

variable "log_analytics_workspace_id" {
  description = "Log Analytics Workspace ID for NSG diagnostic logs (required when enable_diagnostics is true)."
  type        = string
  default     = null
}

variable "tags" {
  description = "Map of tags to assign to the NSG."
  type        = map(string)
  default     = {}
}
