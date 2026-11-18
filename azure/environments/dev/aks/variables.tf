variable "project" {
  description = "Project name used as a prefix for resource names"
  type        = string
}

variable "environment" {
  description = "Environment name (dev, prod)"
  type        = string
}

variable "owner" {
  description = "Owner tag value"
  type        = string
}

variable "acr_name" {
  description = "Existing ACR (from the platform stack) the cluster pulls from"
  type        = string
}

variable "node_vm_size" {
  description = "VM size for the system node pool"
  type        = string
}

variable "node_count" {
  description = "Number of nodes in the system pool"
  type        = number
  default     = 1
}
