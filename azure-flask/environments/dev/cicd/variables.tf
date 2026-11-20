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
  description = "Existing ACR (owned by the platform stack)"
  type        = string
}

variable "github_owner" {
  description = "GitHub user/org that owns the repos (case-sensitive in the OIDC subject)"
  type        = string
}

variable "github_owner_id" {
  description = "Numeric GitHub owner ID (gh api users/OWNER --jq .id), used in immutable OIDC subjects"
  type        = number
}

variable "github_repo_ids" {
  description = "Map of repo name => numeric repo ID (gh api repos/OWNER/REPO --jq .id)"
  type        = map(number)
}
