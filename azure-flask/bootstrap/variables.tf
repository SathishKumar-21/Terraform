variable "resource_group_name" {
  description = "Resource group for Terraform state"
  type        = string
  default     = "tfstate-rg"
}

variable "storage_account_name" {
  description = "Globally unique storage account name for state"
  type        = string
  default     = "tfstatesathish24"
}

variable "location" {
  description = "Azure region"
  type        = string
  default     = "centralindia"
}

variable "tags" {
  description = "Tags for state resources"
  type        = map(string)
  default = {
    purpose    = "terraform-state"
    managed_by = "terraform"
    owner      = "sathish"
  }
}

variable "github_owner" {
  description = "GitHub user/org that owns the Terraform repo"
  type        = string
  default     = "SathishKumar-21"
}

variable "github_owner_id" {
  description = "Numeric GitHub owner ID (gh api users/OWNER --jq .id)"
  type        = number
  default     = 135797362
}

variable "terraform_repo_id" {
  description = "Numeric ID of the Terraform repo (gh api repos/OWNER/Terraform --jq .id)"
  type        = number
  default     = 1438200466
}
