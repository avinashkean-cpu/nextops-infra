variable "name" {
  description = "Name of the Azure Resource Group."
  type        = string

  validation {
    condition     = length(var.name) >= 1 && length(var.name) <= 90
    error_message = "Resource group name must be between 1 and 90 characters."
  }
}

variable "location" {
  description = "Azure region where the resource group will be created."
  type        = string
}

variable "tags" {
  description = "Map of tags to assign to the resource group."
  type        = map(string)
  default     = {}
}
