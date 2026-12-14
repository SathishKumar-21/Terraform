# Owned by environments/dev/network — read here, never modified.
data "azurerm_resource_group" "main" {
  name = "${local.name_prefix}-rg"
}

data "azurerm_subnet" "aks" {
  name                 = "aks-subnet"
  virtual_network_name = "${local.name_prefix}-vnet"
  resource_group_name  = data.azurerm_resource_group.main.name
}

# The ACR (owned by environments/dev/platform) is NOT a data source on purpose: data sources are
# read even by `plan -destroy`, so a missing ACR would make this cluster impossible to destroy.
# Its ID is built from the name in locals.tf; CI's preflight checks it exists before a create.
