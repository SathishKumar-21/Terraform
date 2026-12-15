locals {
  name_prefix = "${var.project}-${var.environment}"

  # Same ID the ACR data source returned; built from names so plan never looks the ACR up.
  acr_id = "${data.azurerm_resource_group.main.id}/providers/Microsoft.ContainerRegistry/registries/${var.acr_name}"

  common_tags = {
    project     = var.project
    environment = var.environment
    managed_by  = "terraform"
    owner       = var.owner
  }
}
