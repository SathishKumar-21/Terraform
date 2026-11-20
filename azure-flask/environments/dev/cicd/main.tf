# CI identity for the docker repo: may push images to our ACR, nothing else.
module "github_docker" {
  source = "../../../modules/github-oidc"

  name                = "${local.name_prefix}-id-gh-docker"
  resource_group_name = data.azurerm_resource_group.main.name
  location            = data.azurerm_resource_group.main.location
  tags                = local.common_tags

  # GitHub's immutable subject format: owner@owner_id/repo@repo_id (IDs are never reused,
  # so a deleted/re-created repo with the same name can't match).
  github_subjects = {
    docker-main = "repo:${var.github_owner}@${var.github_owner_id}/docker@${var.github_repo_ids["docker"]}:ref:refs/heads/main"
  }

  role_assignments = {
    acr-push = {
      scope = data.azurerm_container_registry.acr.id
      role  = "AcrPush"
    }
  }
}
