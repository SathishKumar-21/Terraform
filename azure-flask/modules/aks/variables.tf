variable "name_prefix" {
  description = "Prefix for resource names, e.g. flask-dev"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group for the cluster resource (created by the network stack)"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "subnet_id" {
  description = "Subnet ID for the node pool (bring-your-own subnet)"
  type        = string
}

variable "acr_id" {
  description = "ACR resource ID the kubelet is allowed to pull from"
  type        = string
}

variable "kubernetes_version" {
  description = "Kubernetes version; null = AKS default for the region"
  type        = string
  default     = null
}

variable "node_vm_size" {
  description = "VM size for the system node pool (system pools need >= 2 vCPU and 4 GB RAM)"
  type        = string
}

variable "node_count" {
  description = "Number of nodes in the system pool"
  type        = number
  default     = 1

  validation {
    condition     = var.node_count >= 1 && var.node_count <= 3
    error_message = "Keep the lab cluster between 1 and 3 nodes."
  }
}

variable "os_disk_size_gb" {
  description = "OS disk size per node (AKS default is 128 GB)"
  type        = number
  default     = 30
}

variable "pod_cidr" {
  description = "Overlay range for pod IPs; must not overlap the VNet"
  type        = string
  default     = "192.168.0.0/16"
}

variable "service_cidr" {
  description = "Range for Kubernetes Service IPs; must not overlap the VNet or pod_cidr"
  type        = string
  default     = "172.16.0.0/16"
}

variable "dns_service_ip" {
  description = "CoreDNS service IP; must sit inside service_cidr"
  type        = string
  default     = "172.16.0.10"
}

variable "tags" {
  description = "Tags applied to every taggable resource"
  type        = map(string)
  default     = {}
}
