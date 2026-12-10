variable "name" {
  description = "Name of the user-assigned managed identity"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group to create the identity in"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "github_subjects" {
  description = "Map of credential name => GitHub OIDC subject, e.g. repo:OWNER/REPO:ref:refs/heads/main"
  type        = map(string)

  validation {
    condition     = alltrue([for s in values(var.github_subjects) : startswith(s, "repo:") && !strcontains(s, "*")])
    error_message = "Subjects must start with 'repo:' and contain no wildcards (Entra matches subjects exactly)."
  }
}

variable "role_assignments" {
  description = "Map of name => { scope, role, optional ABAC condition } granted to the identity"
  type = map(object({
    scope             = string
    role              = string
    condition         = optional(string) # ABAC condition, e.g. limit which roles may be assigned
    condition_version = optional(string) # "2.0" whenever condition is set
  }))
  default = {}
}

variable "tags" {
  description = "Tags applied to the identity"
  type        = map(string)
  default     = {}
}
