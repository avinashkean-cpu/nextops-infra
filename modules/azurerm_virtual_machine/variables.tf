variable "name" {
  description = "Name of the Linux Virtual Machine."
  type        = string
}

variable "location" {
  description = "Azure region for the Virtual Machine."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group name."
  type        = string
}

variable "subnet_id" {
  description = "Subnet ID for the VM network interface (no public IP attached)."
  type        = string
}

variable "vm_size" {
  description = "Azure VM size."
  type        = string
  default     = "Standard_B2s"
}

variable "zone" {
  description = "Optional availability zone ('1', '2', or '3')."
  type        = string
  default     = null
}

variable "admin_username" {
  description = "Admin SSH username."
  type        = string
  default     = "azureuser"
}

variable "ssh_public_key" {
  description = "SSH public key for authentication."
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
  description = "Source image SKU."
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
  default     = "StandardSSD_LRS"
}

variable "encryption_at_host_enabled" {
  description = "Enable EncryptionAtHost (requires Microsoft.Compute/EncryptionAtHost subscription feature)."
  type        = bool
  default     = false
}

variable "enable_monitor_agent" {
  description = "Install Azure Monitor Linux Agent extension."
  type        = bool
  default     = true
}

variable "custom_data" {
  description = "Optional cloud-init script (plain text; encoded to base64 by module)."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags to assign to the VM and NIC."
  type        = map(string)
  default     = {}
}
