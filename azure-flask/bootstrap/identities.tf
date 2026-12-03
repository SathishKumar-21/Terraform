# CI identities for the Terraform repo's GitHub Actions pipeline.
# They live here (local state, applied only from the PC) so the pipeline can never
# change its own permissions, and they survive any destroy of the app stacks.

locals {
  # GitHub immutable OIDC subject prefix: OWNER@owner_id/REPO@repo_id (case-sensitive).
  gh_terraform_repo = "repo:${var.github_owner}@${var.github_owner_id}/Terraform@${var.terraform_repo_id}"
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
    # Contributor can't create role assignments; add a constrained RBAC Administrator
    # role later when the aks/cicd stacks move into the pipeline.
    contributor = {
      scope = data.azurerm_subscription.current.id
      role  = "Contributor"
    }
    state = {
      scope = azurerm_storage_account.tfstate.id
      role  = "Storage Blob Data Contributor"
    }
  }
}
