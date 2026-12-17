variable "name" {
  description = "Name of the Linux Virtual Machine Scale Set."
  type        = string
}

variable "location" {
  description = "Azure region for the VMSS."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group name."
  type        = string
}

variable "subnet_id" {
  description = "Subnet ID for VMSS network interfaces."
  type        = string
}

variable "network_security_group_id" {
  description = "Optional NSG ID to attach directly to the VMSS NIC."
  type        = string
  default     = null
}

variable "application_gateway_backend_pool_ids" {
  description = "List of Application Gateway backend address pool IDs."
  type        = list(string)
  default     = []
}

variable "sku" {
  description = "VM size SKU for VMSS instances."
  type        = string
  default     = "Standard_D2s_v5"
}

variable "min_instances" {
  description = "Minimum instance count for autoscaling."
  type        = number
  default     = 2
}

variable "default_instances" {
  description = "Default instance count for autoscaling."
  type        = number
  default     = 2
}

variable "max_instances" {
  description = "Maximum instance count for autoscaling."
  type        = number
  default     = 6
}

variable "scale_out_cpu_threshold" {
  description = "CPU percentage threshold to trigger scale-out."
  type        = number
  default     = 70
}

variable "scale_in_cpu_threshold" {
  description = "CPU percentage threshold to trigger scale-in."
  type        = number
  default     = 25
}

variable "upgrade_mode" {
  description = "Upgrade mode for VMSS ('Manual' or 'Automatic')."
  type        = string
  default     = "Manual"
}

variable "zones" {
  description = "Availability zones for VMSS instances."
  type        = list(string)
  default     = []
}

variable "admin_username" {
  description = "Admin SSH username."
  type        = string
  default     = "azureuser"
}

variable "ssh_public_key" {
  description = "SSH public key for instance authentication (password auth disabled)."
  type        = string
}

variable "image_publisher" {
  description = "Source image publisher."
  type        = string
  default     = "Canonical"
}

variable "image_offer" {
  description = "Source image offer."
  type        = string
  default     = "ubuntu-24_04-lts"
}

variable "image_sku" {
  description = "Source image SKU (Gen2 recommended for Trusted Launch)."
  type        = string
  default     = "server"
}

variable "image_version" {
  description = "Source image version."
  type        = string
  default     = "latest"
}

variable "os_disk_type" {
  description = "OS disk storage account type."
  type        = string
  default     = "Premium_LRS"
}

variable "encryption_at_host_enabled" {
  description = "Enable EncryptionAtHost (requires Microsoft.Compute/EncryptionAtHost subscription feature)."
  type        = bool
  default     = false
}

variable "enable_monitor_agent" {
  description = "Install Azure Monitor Linux Agent extension on VMSS instances."
  type        = bool
  default     = true
}

variable "custom_data" {
  description = "Optional cloud-init script (plain text; encoded to base64 by module)."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags to apply to VMSS and Autoscale resources."
  type        = map(string)
  default     = {}
}
