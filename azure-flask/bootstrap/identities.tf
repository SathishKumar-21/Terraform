# CI identities for the Terraform repo's GitHub Actions pipeline.
# They live here (local state, applied only from the PC) so the pipeline can never
# change its own permissions, and they survive any destroy of the app stacks.

locals {
  # GitHub immutable OIDC subject prefix: OWNER@owner_id/REPO@repo_id (case-sensitive).
  gh_terraform_repo = "repo:${var.github_owner}@${var.github_owner_id}/Terraform@${var.terraform_repo_id}"

  # Roles the pipeline may hand out (built-in role definition GUIDs, same in every tenant).
  # aks stack: AcrPull (kubelet -> ACR), Network Contributor (cluster identity -> subnet).
  delegable_roles = join(", ", [
    "7f951dda-4ed3-4680-a7ca-43fe172d538d", # AcrPull
    "4d97b98b-1d4f-4787-a291-c67834d212e7", # Network Contributor
  ])

  # ABAC condition = "constrained delegation": write/delete of role assignments is
  # allowed ONLY for the roles above. Without it, this identity could grant itself Owner.
  rbac_admin_condition = <<-EOT
    (
     (
      !(ActionMatches{'Microsoft.Authorization/roleAssignments/write'})
     )
     OR
     (
      @Request[Microsoft.Authorization/roleAssignments:RoleDefinitionId] ForAnyOfAnyValues:GuidEquals {${local.delegable_roles}}
     )
    )
    AND
    (
     (
      !(ActionMatches{'Microsoft.Authorization/roleAssignments/delete'})
     )
     OR
     (
      @Resource[Microsoft.Authorization/roleAssignments:RoleDefinitionId] ForAnyOfAnyValues:GuidEquals {${local.delegable_roles}}
     )
    )
  EOT
}

# Read-only: used by PR plans and the plan step on main.
module "tf_plan" {
  source = "../modules/github-oidc"

  name                = "id-gh-terraform-plan"
  resource_group_name = azurerm_resource_group.tfstate.name
  location            = azurerm_resource_group.tfstate.location
  tags                = var.tags

  github_subjects = {
    pull-request = "${local.gh_terraform_repo}:pull_request"
    main         = "${local.gh_terraform_repo}:ref:refs/heads/main"
  }

  role_assignments = {
    reader = {
      scope = data.azurerm_subscription.current.id
      role  = "Reader"
    }
    # plan takes a lock (blob lease) on the state, which is a data-plane write.
    state = {
      scope = azurerm_storage_account.tfstate.id
      role  = "Storage Blob Data Contributor"
    }
  }
}

# Write: only jobs running in the GitHub environment "dev" (required reviewer = you).
module "tf_apply" {
  source = "../modules/github-oidc"

  name                = "id-gh-terraform-apply"
  resource_group_name = azurerm_resource_group.tfstate.name
  location            = azurerm_resource_group.tfstate.location
  tags                = var.tags

  github_subjects = {
    env-dev = "${local.gh_terraform_repo}:environment:dev"
  }

  role_assignments = {
    # Contributor: create/change resources, but NOT role assignments.
    contributor = {
      scope = data.azurerm_subscription.current.id
      role  = "Contributor"
    }
    # The aks stack creates 2 role assignments -> needs roleAssignments/write,
    # limited by the condition to AcrPull + Network Contributor only.
    rbac-admin-constrained = {
      scope             = data.azurerm_subscription.current.id
      role              = "Role Based Access Control Administrator"
      condition         = local.rbac_admin_condition
      condition_version = "2.0"
    }
    state = {
      scope = azurerm_storage_account.tfstate.id
      role  = "Storage Blob Data Contributor"
    }
  }
}
