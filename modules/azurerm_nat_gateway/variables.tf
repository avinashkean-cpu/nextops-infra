variable "name" {
  description = "Name of the NAT Gateway."
  type        = string
}

variable "location" {
  description = "Azure region for the NAT Gateway."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group name."
  type        = string
}

variable "subnet_ids" {
  description = "Map of subnet keys to subnet IDs to associate with the NAT Gateway."
  type        = map(string)
  default     = {}
}

variable "zones" {
  description = "Availability zone for NAT Gateway and Public IP (NAT Gateway supports a single zone or none)."
  type        = list(string)
  default     = []
}

variable "idle_timeout_in_minutes" {
  description = "Idle timeout in minutes for the NAT Gateway (4 to 120)."
  type        = number
  default     = 10
}

variable "tags" {
  description = "Tags to apply to the NAT Gateway resources."
  type        = map(string)
  default     = {}
}
