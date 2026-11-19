module "aks" {
  source = "../../../modules/aks"

  name_prefix         = local.name_prefix
  resource_group_name = data.azurerm_resource_group.main.name
  location            = data.azurerm_resource_group.main.location
  subnet_id           = data.azurerm_subnet.aks.id
  acr_id              = data.azurerm_container_registry.acr.id
  node_vm_size        = var.node_vm_size
  node_count          = var.node_count
  tags                = local.common_tags
}
