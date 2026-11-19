# Owned by environments/dev/network — read here, never modified.
data "azurerm_resource_group" "main" {
  name = "${local.name_prefix}-rg"
}

data "azurerm_subnet" "aks" {
  name                 = "aks-subnet"
  virtual_network_name = "${local.name_prefix}-vnet"
  resource_group_name  = data.azurerm_resource_group.main.name
}

# Owned by environments/dev/platform — read here, never modified.
data "azurerm_container_registry" "acr" {
  name                = var.acr_name
  resource_group_name = data.azurerm_resource_group.main.name
}
